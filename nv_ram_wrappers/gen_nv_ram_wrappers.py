import math
import os

OUT_DIR = os.path.expanduser("~/nv_ram_wrappers/generated")
os.makedirs(OUT_DIR, exist_ok=True)

# (type, depth, width, list_of_macro_widths)
CONFIGS = [
    # Nhom rws
    ("rws",    256, 512, [72]*8),
    ("rws",     32, 768, [72]*11),
    ("rws",     32, 544, [72]*8),
    ("rws",     32, 512, [72]*7 + [8]),
    ("rws",     64, 116, [72]*2),
    # Nhom rwsp (co them ore)
    ("rwsp",   245, 514, [72]*7 + [12]),
    ("rwsp",   160, 514, [72]*7 + [12]),
    ("rwsp",    80, 514, [72]*7 + [12]),
    ("rwsp",    61, 514, [72]*7 + [12]),
    ("rwsp",    80, 256, [72]*4),
    # Nhom rwsthp (co them ore, byp_sel, dbyp)
    ("rwsthp",  60, 168, [72]*2 + [12]*2),
    ("rwsthp",  80,  72, [72]),
]

def gen_wrapper(ram_type, depth, width, macro_widths):
    mod_name = f"nv_ram_{ram_type}_{depth}x{width}"
    addr_w = math.ceil(math.log2(depth))
    num_banks = math.ceil(depth / 128)
    total_w = sum(macro_widths)
    pad_w = total_w - width

    ports = ["clk", "ra", "re"]
    if ram_type in ("rwsp", "rwsthp"):
        ports.append("ore")
    ports += ["dout", "wa", "we", "di"]
    if ram_type == "rwsthp":
        ports += ["byp_sel", "dbyp"]
    ports.append("pwrbus_ram_pd")

    lines = [
        "`timescale 1ns / 10ps",
        f"module {mod_name} (",
        ",\n".join(f"    {p}" for p in ports),
        ");",
        "parameter FORCE_CONTENTION_ASSERTION_RESET_ACTIVE = 1'b0;",
        "",
        "input                clk;",
        f"input  [{addr_w-1}:0]   ra;",
        "input                re;",
    ]
    if ram_type in ("rwsp", "rwsthp"):
        lines.append("input                ore;")
    lines += [
        f"output [{width-1}:0]   dout;",
        f"input  [{addr_w-1}:0]   wa;",
        "input                we;",
        f"input  [{width-1}:0]   di;",
    ]
    if ram_type == "rwsthp":
        lines += [
            "input                byp_sel;",
            f"input  [{width-1}:0]   dbyp;",
        ]
    lines += [
        "input  [31:0]        pwrbus_ram_pd;",
        "",
    ]

    if pad_w > 0:
        lines.append(f"wire [{total_w-1}:0] di_pad = {{{pad_w}'b0, di}};")
    else:
        lines.append(f"wire [{total_w-1}:0] di_pad = di;")

    for b in range(num_banks):
        lines.append(f"wire [{total_w-1}:0] dout_bank{b};")

    lines.append("")
    if num_banks == 1:
        # Mo rong dia chi len 7 bit neu addr_w < 7
        pad_a = 7 - addr_w
        wa_expr = f"{{{pad_a}'b0, wa}}" if pad_a > 0 else "wa"
        ra_expr = f"{{{pad_a}'b0, ra}}" if pad_a > 0 else "ra"
        lines.append(f"wire [6:0] wa_b = {wa_expr};")
        lines.append(f"wire [6:0] ra_b = {ra_expr};")
        lines.append("wire wr_bank0 = we;")
        lines.append("wire rd_bank0 = re;")
    else:
        # num_banks == 2
        lines.append("wire [6:0] wa_b = wa[6:0];")
        lines.append("wire [6:0] ra_b = ra[6:0];")
        lines.append("wire wr_bank0 = we & ~wa[7];")
        lines.append("wire wr_bank1 = we &  wa[7];")
        lines.append("wire rd_bank0 = re & ~ra[7];")
        lines.append("wire rd_bank1 = re &  ra[7];")
        lines.append("")
        lines.append("reg ra_msb_d;")
        lines.append("always @(posedge clk) begin")
        lines.append("    if (re)")
        lines.append("        ra_msb_d <= ra[7];")
        lines.append("end")

    lines.append("")
    for b in range(num_banks):
        offset = 0
        for idx, mw in enumerate(macro_widths):
            hi = offset + mw - 1
            lo = offset
            lines += [
                f"dpram_1rw_1r_128x{mw} u_b{b}_m{idx} (",
                "    .clk0  (clk),",
                f"    .csb0  (~wr_bank{b}),",
                f"    .web0  (~wr_bank{b}),",
                "    .ADDR0 (wa_b),",
                f"    .DIN0  (di_pad[{hi}:{lo}]),",
                "    .DOUT0 (),",
                "    .clk1  (clk),",
                f"    .csb1  (~rd_bank{b}),",
                "    .ADDR1 (ra_b),",
                f"    .DOUT1 (dout_bank{b}[{hi}:{lo}])",
                ");",
            ]
            offset += mw

    lines.append("")
    if num_banks == 1:
        lines.append(f"wire [{width-1}:0] dout_mux = dout_bank0[{width-1}:0];")
    else:
        lines.append(f"wire [{width-1}:0] dout_mux = ra_msb_d ? dout_bank1[{width-1}:0] : dout_bank0[{width-1}:0];")

    # Chong X-propagation khi re = 0 ma khong lam tang chu ky tre
    lines += [
        "",
        "reg re_d;",
        f"reg [{width-1}:0] dout_hold;",
        "always @(posedge clk) begin",
        "    re_d <= re;",
        "    if (re_d)",
        "        dout_hold <= dout_mux;",
        "end",
        f"wire [{width-1}:0] ram_dout = re_d ? dout_mux : dout_hold;",
    ]

    if ram_type == "rws":
        lines.append("assign dout = ram_dout;")
    elif ram_type == "rwsp":
        lines += [
            "",
            f"reg [{width-1}:0] dout_ore;",
            "always @(posedge clk) begin",
            "    if (ore)",
            "        dout_ore <= ram_dout;",
            "end",
            "assign dout = dout_ore;",
        ]
    elif ram_type == "rwsthp":
        lines += [
            "",
            f"wire [{width-1}:0] dout_pre = byp_sel ? dbyp : ram_dout;",
            f"reg  [{width-1}:0] dout_ore;",
            "always @(posedge clk) begin",
            "    if (ore)",
            "        dout_ore <= dout_pre;",
            "end",
            "assign dout = dout_ore;",
        ]

    lines += ["", "endmodule", ""]
    out_path = os.path.join(OUT_DIR, f"{mod_name}.v")
    with open(out_path, "w") as f:
        f.write("\n".join(lines))
    print(f"Generated: {out_path} ({num_banks} bank x {len(macro_widths)} macro = {num_banks*len(macro_widths)} macros)")

for cfg in CONFIGS:
    gen_wrapper(*cfg)

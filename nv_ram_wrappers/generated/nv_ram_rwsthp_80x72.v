`timescale 1ns / 10ps
module nv_ram_rwsthp_80x72 (
    clk,
    ra,
    re,
    ore,
    dout,
    wa,
    we,
    di,
    byp_sel,
    dbyp,
    pwrbus_ram_pd
);
parameter FORCE_CONTENTION_ASSERTION_RESET_ACTIVE = 1'b0;

input                clk;
input  [6:0]   ra;
input                re;
input                ore;
output [71:0]   dout;
input  [6:0]   wa;
input                we;
input  [71:0]   di;
input                byp_sel;
input  [71:0]   dbyp;
input  [31:0]        pwrbus_ram_pd;

wire [71:0] di_pad = di;
wire [71:0] dout_bank0;

wire [6:0] wa_b = wa;
wire [6:0] ra_b = ra;
wire wr_bank0 = we;
wire rd_bank0 = re;

dpram_1rw_1r_128x72 u_b0_m0 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[71:0]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[71:0])
);

wire [71:0] dout_mux = dout_bank0[71:0];

reg re_d;
reg [71:0] dout_hold;
always @(posedge clk) begin
    re_d <= re;
    if (re_d)
        dout_hold <= dout_mux;
end
wire [71:0] ram_dout = re_d ? dout_mux : dout_hold;

wire [71:0] dout_pre = byp_sel ? dbyp : ram_dout;
reg  [71:0] dout_ore;
always @(posedge clk) begin
    if (ore)
        dout_ore <= dout_pre;
end
assign dout = dout_ore;

endmodule

`timescale 1ns / 10ps
module nv_ram_rws_256x512 (
    clk,
    ra,
    re,
    dout,
    wa,
    we,
    di,
    pwrbus_ram_pd
);
parameter FORCE_CONTENTION_ASSERTION_RESET_ACTIVE = 1'b0;

input          clk;
input  [7:0]   ra;
input          re;
output [511:0] dout;
input  [7:0]   wa;
input          we;
input  [511:0] di;
input  [31:0]  pwrbus_ram_pd; // Bo qua khi map sang OpenRAM

// Mo rong chieu rong tu 512 bit len 576 bit (8 x 72 bit)
wire [575:0] di_pad = {64'b0, di};

wire [575:0] dout_bank0;
wire [575:0] dout_bank1;

// Giai ma chon bank theo bit MSB dia chi (active-low cho OpenRAM)
wire wr_bank0 = we & ~wa[7];
wire wr_bank1 = we &  wa[7];
wire rd_bank0 = re & ~ra[7];
wire rd_bank1 = re &  ra[7];

// Luu lai bit MSB dia chi doc de chon MUX dau ra o cung chu ky doc
reg ra_msb_d;
always @(posedge clk) begin
    if (re)
        ra_msb_d <= ra[7];
end

// Ghep 2 bank x 8 macro dpram_1rw_1r_128x72
genvar i;
generate
    for (i = 0; i < 8; i = i + 1) begin : gen_macro
        // Bank 0: dia chi 0..127
        dpram_1rw_1r_128x72 u_b0 (
            .clk0  (clk),
            .csb0  (~wr_bank0),
            .web0  (~wr_bank0),
            .ADDR0 (wa[6:0]),
            .DIN0  (di_pad[72*i +: 72]),
            .DOUT0 (),
            .clk1  (clk),
            .csb1  (~rd_bank0),
            .ADDR1 (ra[6:0]),
            .DOUT1 (dout_bank0[72*i +: 72])
        );

        // Bank 1: dia chi 128..255
        dpram_1rw_1r_128x72 u_b1 (
            .clk0  (clk),
            .csb0  (~wr_bank1),
            .web0  (~wr_bank1),
            .ADDR0 (wa[6:0]),
            .DIN0  (di_pad[72*i +: 72]),
            .DOUT0 (),
            .clk1  (clk),
            .csb1  (~rd_bank1),
            .ADDR1 (ra[6:0]),
            .DOUT1 (dout_bank1[72*i +: 72])
        );
    end
endgenerate

assign dout = ra_msb_d ? dout_bank1[511:0] : dout_bank0[511:0];

endmodule

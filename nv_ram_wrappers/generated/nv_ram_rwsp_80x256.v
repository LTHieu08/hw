`timescale 1ns / 10ps
module nv_ram_rwsp_80x256 (
    clk,
    ra,
    re,
    ore,
    dout,
    wa,
    we,
    di,
    pwrbus_ram_pd
);
parameter FORCE_CONTENTION_ASSERTION_RESET_ACTIVE = 1'b0;

input                clk;
input  [6:0]   ra;
input                re;
input                ore;
output [255:0]   dout;
input  [6:0]   wa;
input                we;
input  [255:0]   di;
input  [31:0]        pwrbus_ram_pd;

wire [287:0] di_pad = {32'b0, di};
wire [287:0] dout_bank0;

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
dpram_1rw_1r_128x72 u_b0_m1 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[143:72]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[143:72])
);
dpram_1rw_1r_128x72 u_b0_m2 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[215:144]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[215:144])
);
dpram_1rw_1r_128x72 u_b0_m3 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[287:216]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[287:216])
);

wire [255:0] dout_mux = dout_bank0[255:0];

reg re_d;
reg [255:0] dout_hold;
always @(posedge clk) begin
    re_d <= re;
    if (re_d)
        dout_hold <= dout_mux;
end
wire [255:0] ram_dout = re_d ? dout_mux : dout_hold;

reg [255:0] dout_ore;
always @(posedge clk) begin
    if (ore)
        dout_ore <= ram_dout;
end
assign dout = dout_ore;

endmodule

`timescale 1ns / 10ps
module nv_ram_rws_32x768 (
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

input                clk;
input  [4:0]   ra;
input                re;
output [767:0]   dout;
input  [4:0]   wa;
input                we;
input  [767:0]   di;
input  [31:0]        pwrbus_ram_pd;

wire [791:0] di_pad = {24'b0, di};
wire [791:0] dout_bank0;

wire [6:0] wa_b = {2'b0, wa};
wire [6:0] ra_b = {2'b0, ra};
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
dpram_1rw_1r_128x72 u_b0_m4 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[359:288]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[359:288])
);
dpram_1rw_1r_128x72 u_b0_m5 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[431:360]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[431:360])
);
dpram_1rw_1r_128x72 u_b0_m6 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[503:432]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[503:432])
);
dpram_1rw_1r_128x72 u_b0_m7 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[575:504]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[575:504])
);
dpram_1rw_1r_128x72 u_b0_m8 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[647:576]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[647:576])
);
dpram_1rw_1r_128x72 u_b0_m9 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[719:648]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[719:648])
);
dpram_1rw_1r_128x72 u_b0_m10 (
    .clk0  (clk),
    .csb0  (~wr_bank0),
    .web0  (~wr_bank0),
    .ADDR0 (wa_b),
    .DIN0  (di_pad[791:720]),
    .DOUT0 (),
    .clk1  (clk),
    .csb1  (~rd_bank0),
    .ADDR1 (ra_b),
    .DOUT1 (dout_bank0[791:720])
);

wire [767:0] dout_mux = dout_bank0[767:0];

reg re_d;
reg [767:0] dout_hold;
always @(posedge clk) begin
    re_d <= re;
    if (re_d)
        dout_hold <= dout_mux;
end
wire [767:0] ram_dout = re_d ? dout_mux : dout_hold;
assign dout = ram_dout;

endmodule

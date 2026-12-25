`timescale 1ns / 10ps
module tb_rws_256x512;

    reg          clk = 0;
    reg  [7:0]   ra  = 0;
    reg          re  = 0;
    wire [511:0] dout;
    reg  [7:0]   wa  = 0;
    reg          we  = 0;
    reg  [511:0] di  = 0;

    // Chu ky clock 20ns (du lon cho DELAY=3 cua OpenRAM)
    always #10 clk = ~clk;

    nv_ram_rws_256x512 dut (
        .clk           (clk),
        .ra            (ra),
        .re            (re),
        .dout          (dout),
        .wa            (wa),
        .we            (we),
        .di            (di),
        .pwrbus_ram_pd (32'b0)
    );

    reg [511:0] pat0, pat1;

    initial begin
        pat0 = {8{64'h0123_4567_89AB_CDEF}};
        pat1 = {8{64'hFEDC_BA98_7654_3210}};

        // Doi on dinh ban dau
        repeat (2) @(posedge clk);

        // 1. Ghi Bank 0 (wa = 5, wa[7]=0)
        @(negedge clk);
        we = 1; wa = 8'd5; di = pat0;
        @(posedge clk);
        @(negedge clk);
        we = 0;

        // 2. Ghi Bank 1 (wa = 135, wa[7]=1)
        we = 1; wa = 8'd135; di = pat1;
        @(posedge clk);
        @(negedge clk);
        we = 0;

        // 3. Doc lai Bank 0 (ra = 5)
        re = 1; ra = 8'd5;
        @(posedge clk); // Canh len chot lenh doc
        @(negedge clk);
        re = 0;
        #5; // Cho sau DELAY=3 cua OpenRAM
        if (dout === pat0)
            $display("[PASS] Bank 0 (addr 5) khop du lieu 512-bit!");
        else
            $display("[FAIL] Bank 0 sai! dout[63:0] = %h", dout[63:0]);

        // 4. Doc lai Bank 1 (ra = 135)
        @(negedge clk);
        re = 1; ra = 8'd135;
        @(posedge clk);
        @(negedge clk);
        re = 0;
        #5;
        if (dout === pat1)
            $display("[PASS] Bank 1 (addr 135) khop du lieu 512-bit!");
        else
            $display("[FAIL] Bank 1 sai! dout[63:0] = %h", dout[63:0]);

        // 5. Kiem tra dout khi re = 0 o chu ky tiep theo
        @(posedge clk);
        #5;
        $display("[INFO] Khi re=0, dout[63:0] = %h", dout[63:0]);

        $finish;
    end
endmodule

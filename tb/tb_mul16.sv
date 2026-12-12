`timescale 1ns/1ps
// =============================================================
// Testbench Lab 5 cho mul16 - KHUNG. Sinh vien viet cac phan TODO
// theo tung buoc cua tai lieu Lab 5. Chay: make sim TB_TOP=tb_mul16
// =============================================================
module tb_mul16;
    localparam int W    = 16;
    localparam int N    = 300;   // so phep nhan ngau nhien
    localparam int MAXQ = 16;    // so o cua hang doi ket qua mong doi

    logic           clk = 0;
    logic           rst;
    logic           req_valid, req_ready;
    logic [W-1:0]   a, b;
    logic           resp_valid, resp_ready;
    logic [2*W-1:0] p;

    int          errors = 0;
    int          n_gui  = 0;     // so yeu cau da duoc nhan (driver dem)
    int          n_nhan = 0;     // so ket qua da nhan (scoreboard dem)
    int unsigned r;

    mul16 #(.W(W)) dut (
        .clk(clk), .rst(rst),
        .req_valid(req_valid), .req_ready(req_ready), .a(a), .b(b),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .p(p)
    );

    always #5 clk = ~clk;   // chu ky 10 ns

    // ---------- Driver ----------
    // Dat a, b, req_valid = 1 roi giu nguyen den canh len co req_ready = 1.
    task automatic gui(input logic [W-1:0] x, input logic [W-1:0] y);
        a       =x;
        b       =y;
        req_valid = 1'b1;
        do begin
            @(posedge clk);
        end while (!req_ready);
        #1;
        req_valid = 1'b0;
        n_gui     = n_gui + 1;
    endtask

    task automatic nghi(input int k);
        repeat (k) @(posedge clk);
        if (k > 0) #1;
    endtask

    // ---------- Backpressure ----------
    initial resp_ready = 1'b1;   // TODO (buoc 3): thay bang resp_ready ngau nhien
logic           prev_req_valid, prev_req_ready;
    logic [W-1:0]   prev_a, prev_b;
    logic           prev_resp_valid, prev_resp_ready;
    logic [2*W-1:0] prev_p;
    always @(posedge clk) begin
        if (rst) begin
            resp_ready <= 1'b1;
        end else begin
            #1;
            resp_ready <= ($urandom % 2 == 0);
        end
    end
    // ---------- Scoreboard, kiem tra giao thuc, do phu ----------
    logic [2*W-1:0] exp_q [0:MAXQ-1];   // hang doi vong: ket qua mong doi
    int             wr = 0, rd = 0;     // vi tri ghi, vi tri doc

    always @(posedge clk) begin
        if (rst) begin
            wr = 0;
            rd = 0;
            // A1: req_valid=1 nhung chua handshake (!req_ready) -> giu nguyen req_valid, a, b
            if (prev_req_valid && !prev_req_ready) begin
                if (!req_valid || (a !== prev_a) || (b !== prev_b)) begin
                    errors = errors + 1;
                    $display("LOI A1 [%0t]: doi tin hieu req/a/b khi !req_ready", $time);
                end
            end

            // A2: resp_valid=1 nhung chua nhan (!resp_ready) -> giu nguyen resp_valid va p
            if (prev_resp_valid && !prev_resp_ready) begin
                if (!resp_valid || (p !== prev_p)) begin
                    errors = errors + 1;
                    $display("LOI A2 [%0t]: doi resp_valid/p khi !resp_ready", $time);
                end
            end

            // A3: tin hieu dieu khien khong duoc la X/Z sau reset
            if ($isunknown(req_valid) || $isunknown(req_ready) ||
                $isunknown(resp_valid) || $isunknown(resp_ready)) begin
                errors = errors + 1;
                $display("LOI A3 [%0t]: tin hieu valid/ready co gia tri X/Z", $time);
            end

            // A4: khi handshake resp (resp_valid && resp_ready), p khong duoc la X/Z
            if (resp_valid && resp_ready && $isunknown(p)) begin
                errors = errors + 1;
                $display("LOI A4 [%0t]: ket qua p co gia tri X/Z", $time);
            end
        end else begin
            if (req_valid && req_ready) begin
                exp_q[wr] = {{W{1'b0}}, a} * {{W{1'b0}}, b};
                wr = (wr + 1) % MAXQ;
            end
            if (resp_valid && resp_ready) begin
                if (p !== exp_q[rd]) begin
                    errors = errors + 1;
                    $display("LOI [%0t]: p=%0d (0x%08h), mong doi=%0d (0x%08h)",
                             $time, p, p, exp_q[rd], exp_q[rd]);
                end
                rd     = (rd + 1) % MAXQ;
                n_nhan = n_nhan + 1;
            end
        end
    end
    // TODO (buoc 4): kiem tra giao thuc A1-A4 (trong cung khoi always)
    // TODO (buoc 5): dem do phu (trong cung khoi always)

    // ---------- Chuong trinh chinh ----------
    int t;
    initial begin
        $dumpfile("sim/dump.vcd");
        $dumpvars(0, tb_mul16);
        rst = 1; req_valid = 0; a = '0; b = '0;
        repeat (3) @(posedge clk);
        #1;
        rst = 0;

        gui(16'd13,    16'd11);
        gui(16'd0,     16'd0);
        gui(16'd1,     16'd1);
        gui(16'hFFFF,  16'hFFFF);
        gui(16'h8000,  16'd2);
        gui(16'd3,     16'h8001);
        gui(16'd12345, 16'd0);
        gui(16'd0,     16'hFFFF);
        repeat (N) begin
            r = $urandom;
            if (r[1:0] == 2'b00) nghi(r[3:2]);   // 1/4 so lan nghi 0..3 chu ky
            r = $urandom;
            gui(r[15:0], r[31:16]);
        end

        // cho nhan het ket qua, toi da 2000 chu ky
        t = 0;
        while (n_nhan < n_gui && t < 2000) begin
            @(posedge clk);
            t = t + 1;
        end

        // TODO (buoc 5): in do phu va bao loi neu thieu

        if (n_gui != N + 8) begin
            errors = errors + 1;
            $display("LOI: driver moi gui %0d/%0d yeu cau", n_gui, N + 8);
        end
        if (n_nhan != n_gui) begin
            errors = errors + 1;
            $display("LOI: gui %0d yeu cau, nhan %0d ket qua", n_gui, n_nhan);
        end
        if (errors == 0) $display("PASS: tb_mul16 %0d/%0d phep nhan dung", n_nhan, n_gui);
        else             $display("FAIL: tb_mul16 co %0d loi", errors);
        prev_req_valid  = req_valid;
            prev_req_ready  = req_ready;
            prev_a          = a;
            prev_b          = b;
            prev_resp_valid = resp_valid;
            prev_resp_ready = resp_ready;
            prev_p          = p;
        $finish;
    end

    // Chong treo
    initial begin
        #2000000;
        $display("FAIL: het thoi gian (gui %0d, nhan %0d)", n_gui, n_nhan);
        $finish;
    end
endmodule

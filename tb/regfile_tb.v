`timescale 1ns/1ps

module regfile_tb;

    reg [4:0] rs1, rs2, rd;
    reg [31:0] wd;
    reg we, clk;

    wire [31:0] rd1, rd2;
    reg [31:0] mrd1, mrd2;

    reg [31:0] model [31:0];

    integer passed = 0;
    integer failed = 0;
    integer fd, i;

    reg [4:0] x, y, waddr;
    reg [31:0] data;
    reg enable;

    always #5 clk = ~clk;

    // DUT
    regfile dut(
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .we(we),
        .clk(clk),
        .rd1(rd1),
        .rd2(rd2)
    );

    // TASK TO INITIALIZE ALL REGISTERS
    task reg_init;
        integer i;

        begin
            we = 1'b1;

            for(i = 0; i <= 31; i = i + 1) begin
                model[i] = 32'b0;
                rd = i;
                wd = 32'b0;

                @(posedge clk);
                #1;
            end

            we = 1'b0;
        end
    endtask

    // TASK TO WRITE INPUT DATA AT INPUT ADDRESS
    task write;
        input [31:0] data;
        input [4:0] addr;
        input enable;

        begin
            @(negedge clk);

            we = enable;
            wd = data;
            rd = addr;

            if(enable && addr != 5'b0)
                model[addr] = data;

            @(posedge clk);
            #1;

            we = 1'b0;
        end
    endtask

    // TASK TO READ AND VERIFY TWO GIVEN ADDRESSES
    task read;
        input [4:0] addr1;
        input [4:0] addr2;

        begin
            rs1 = addr1;
            rs2 = addr2;

            mrd1 = model[addr1];
            mrd2 = model[addr2];

            #1;

            if(mrd1 === rd1 && mrd2 === rd2) begin
                passed = passed + 1;

                $fdisplay(fd,"%0d,%0d,%0d,%0d,%0d,%0d,PASS",
                          rs1,rs2,mrd1,rd1,mrd2,rd2);
            end
            else begin
                failed = failed + 1;

                $fdisplay(fd,"%0d,%0d,%0d,%0d,%0d,%0d,FAIL",
                          rs1,rs2,mrd1,rd1,mrd2,rd2);
            end
        end
    endtask

    initial begin

        // INITIALIZE SIGNALS
        clk = 0;
        we = 0;
        rs1 = 0;
        rs2 = 0;
        rd = 0;
        wd = 0;

        // OPEN CSV FILE
        fd = $fopen("regfile_read_results.csv", "w");

        if(fd == 0) begin
            $display("Could not open file");
            $finish;
        end

        $fdisplay(fd,
        "RS1,RS2,EXPECTED RD1,ACTUAL RD1,EXPECTED RD2,ACTUAL RD2,STATUS");

        // INITIALIZE REGISTER FILE AND MODEL
        reg_init;

        // SEQUENTIAL WRITE
        for(i = 1; i < 32; i = i + 1) begin
            write(i * 100, i, 1);
        end

        // SEQUENTIAL READ
        for(i = 0; i < 32; i = i + 1) begin
            read(i, (i + 1) % 32);
        end

        // DIRECTED TEST: WRITE TO X0
        write(999, 0, 1);
        read(0, 0);

        // DIRECTED TEST: WRITE ENABLE DISABLED
        write(999, 5, 0);
        read(5, 5);

        // RANDOMIZED READ AND WRITE
        repeat(1000) begin
            waddr = $random;
            data = $random;
            enable = $random;
            x = $random;
            y = $random;
            write(data, waddr, enable);
            // Verify the destination register
            read(waddr, waddr);
            // Verify two independently selected registers
            read(x, y);
        end
        // CLOSE CSV FILE
        $fclose(fd);
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $finish;
    end
endmodule
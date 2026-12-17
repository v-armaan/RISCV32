`timescale 1ns/1ps

module alu_tb;

    reg [31:0] A, B;
    reg [3:0] alu_op;
    wire [31:0] result;
    wire zero;

    integer passed = 0;
    integer failed = 0;
    integer fd;

    reg [31:0] x, y;

    // DUT
    alu dut(
        .A(A),
        .B(B),
        .alu_op(alu_op),
        .result(result),
        .zero(zero)
    );

    // Self-checking task with CSV logging
    task check;
        input [31:0] a,b;
        input [3:0] op;
        input [31:0] expected;

        begin
            A = a;
            B = b;
            alu_op = op;

            #10;

            if(result === expected &&
               zero === (expected == 0)) begin
                passed = passed + 1;
                $fdisplay(fd, "%d,%d,%b,%d,%d,%b,PASS",a,b,op,expected,result,zero);
            end
            else begin
                failed = failed + 1;
                $fdisplay(fd, "%d,%d,%b,%d,%d,%b,FAIL",a,b,op,expected,result,zero);
            end
        end
    endtask


    initial begin
        fd = $fopen("alu_results.csv", "w");

        if(fd == 0) begin
            $display("Could not open file");
            $finish;
        end

        $fdisplay(fd, "A,B,Operation,Expected,Actual,Zero,Status");

        repeat(100) begin
            x = $random;
            y = $random;

            check(x,y,4'b0000,x+y); // ADD
            check(x,y,4'b0001,x-y); // SUB
            check(x,y,4'b0010,x&y); //AND
            check(x,y,4'b0011,x|y); // OR
            check(x,y,4'b0100,x^y); // XOR
            check(x,y,4'b0101,x<<y[4:0]);//sll
            check(x,y,4'b0110,x>>y[4:0]);//srl
            check(x,y,4'b0111,$signed(x)>>>y[4:0]);//sra
            check(x,y,4'b1000,$signed(x)<$signed(y));//slt
            check(x,y,4'b1001,x<y);//sltu

        end
            check(10, 10, 4'b0001, 0); // Zero flag
            check(0, 0, 4'b0000, 0);   // Zero operands
            check(32'hFFFFFFFF, 1, 4'b0000, 0); // Overflow
            check(0, 1, 4'b0001, 32'hFFFFFFFF); // Underflow
            // Arithmetic vs logical right shift
            check(32'h80000000, 1, 4'b0110, 32'h40000000);
            check(32'h80000000, 1, 4'b0111, 32'hC0000000);

            // Signed vs unsigned comparison (-1 vs 1)
            check(32'hFFFFFFFF, 1, 4'b1000, 1);
            check(32'hFFFFFFFF, 1, 4'b1001, 0);

            // Shift boundaries
            check(1, 31, 4'b0101, 32'h80000000);
            check(1, 0, 4'b0101, 1);
            check(1, 32, 4'b0101, 1);

        $fclose(fd);

        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);

        $finish;
    end

endmodule
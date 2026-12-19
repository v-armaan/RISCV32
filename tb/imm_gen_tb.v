`timescale 1ns/1ps

module imm_gen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    integer passed = 0;
    integer failed = 0;
    integer fd;

    reg [31:0] i_imm, s_imm, b_imm, u_imm, j_imm;

    // DUT
    imm_gen dut(
        .instr(instr),
        .imm(imm)
    );

    // SELF-CHECKING TASK
    task check;
        input [31:0] instruction;
        input [31:0] expected;

        begin
            instr = instruction;
            #10;

            if(imm === expected) begin
                passed = passed + 1;

                $fdisplay(fd,"%h,%b,%h,%h,PASS",
                          instr,instr[6:0],expected,imm);
            end
            else begin
                failed = failed + 1;

                $fdisplay(fd,"%h,%b,%h,%h,FAIL",
                          instr,instr[6:0],expected,imm);
            end
        end
    endtask

    // TASK TO CONSTRUCT AND TEST INSTRUCTIONS
    task test_formats;
        input [31:0] i_val, s_val, b_val, u_val, j_val;

        begin

            // I-TYPE: ADDI
            check({i_val[11:0],5'd2,3'b000,5'd1,7'b0010011},i_val);
            // I-TYPE: LW
            check({i_val[11:0],5'd2,3'b010,5'd1,7'b0000011},i_val);
            // I-TYPE: JALR
            check({i_val[11:0],5'd2,3'b000,5'd1,7'b1100111},i_val);
            // S-TYPE: SW
            check({s_val[11:5],5'd3,5'd2,3'b010,s_val[4:0],7'b0100011}, s_val);
            // B-TYPE: BEQ
            check({b_val[12],b_val[10:5],5'd3,5'd2,3'b000,b_val[4:1],b_val[11],7'b1100011},b_val);
            // U-TYPE: LUI
            check({u_val[31:12],5'd1,7'b0110111}, u_val);
            // U-TYPE: AUIPC
            check({u_val[31:12],5'd1,7'b0010111}, u_val);
            // J-TYPE: JAL
            check({j_val[20],j_val[10:1],j_val[11],j_val[19:12],5'd1,7'b1101111}, j_val);
            // R-TYPE: ADD (no immediate)
            check(32'h003100B3, 32'b0);

        end
    endtask

    initial begin

        instr = 0;

        fd = $fopen("imm_gen_results.csv", "w");

        if(fd == 0) begin
            $display("Could not open file");
            $finish;
        end

        $fdisplay(fd,"Instruction,Opcode,Expected,Actual,Status");

        // DIRECTED TEST: ZERO IMMEDIATES
        test_formats(0, 0, 0, 0, 0);

        // DIRECTED TEST: MINIMUM VALUES
        test_formats(
            -2048,
            -2048,
            -4096,
            32'h80000000,
            -1048576
        );

        // DIRECTED TEST: MAXIMUM VALUES
        test_formats(
            2047,
            2047,
            4094,
            32'hFFFFF000,
            1048574
        );

        // RANDOMIZED TESTS
        repeat(1000) begin

            i_imm = ($random & 32'hFFF) - 2048;//range of 12 bit signed number:-2048 to 2047
            s_imm = ($random & 32'hFFF) - 2048;//range of 12 bit signed number:-2048 to 2047

            b_imm = (($random & 32'hFFF) - 2048) * 2;//-4096 to 4094

            u_imm = $random & 32'hFFFFF000;

            j_imm = (($random & 32'hFFFFF) - 524288) * 2;

            test_formats(i_imm,s_imm,b_imm,u_imm,j_imm);//−1048576 to 1048574

        end

        $fclose(fd);

        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);

        $finish;

    end

endmodule
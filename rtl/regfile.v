module regfile(
    input [4:0]rs1,
    input [4:0]rs2,
    input [4:0]rd,
    input [31:0]wd,
    input we,clk,
    output [31:0]rd1,
    output [31:0]rd2
);
    reg [31:0]r[31:0];//32 registers each 32 bits wide
    //COMBINATIONAL READ LOGIC
    assign rd1=(rs1!=5'b0)?r[rs1]:32'b0;
    assign rd2=(rs2!=5'b0)?r[rs2]:32'b0;

    //SEQUENTIAL WRITE LOGIC
    always@(posedge clk)begin
        if(we && rd!=5'b0)
            r[rd]<=wd;
    end

    
endmodule
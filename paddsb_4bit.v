/*module paddsb_4bit(A, B, Sum);
    input[3:0] A, B;
    output[3:0] Sum;

    wire [3:0] G;
    wire [3:0] P;
    wire [4:0] C;
    wire [3:0] S;

    assign G = A & B;
    assign P = A ^ B;

    assign C[0] = 1'b0;
    assign C[1] = G[0] | (P[0] & C[0]);
    assign C[2] = G[1] | (P[1] & C[1]);
    assign C[3] = G[2] | (P[2] & C[2]);
    assign Cout = G[3] | (P[3] & C[3]);

    assign S = P ^ C;

    assign Ovfl = C[3] ^ Cout;

    assign Sum = Ovfl?(B[3]?4'b1000:4'b0111):S;
    
endmodule

*/

module PADDSB (Sum, A, B, Error);

    input [15:0] A, B;
    output [15:0] Sum;
    output Error;

    wire [15:0] temp_Sum;
    wire [3:0] sum0, sum1, sum2, sum3;
    wire ovfl0,ovfl1,ovfl2,ovfl3;
    wire cout0,cout1,cout2,cout3;

    cla_4bit add0 (.A(A[3:0]),   .B(B[3:0]),   .Cin(1'b0), .sum(sum0), .cout(cout0), .ovfl(ovfl0));
    cla_4bit add1 (.A(A[7:4]),   .B(B[7:4]),   .Cin(1'b0), .sum(sum1), .cout(cout1), .ovfl(ovfl1));
    cla_4bit add2 (.A(A[11:8]),  .B(B[11:8]),  .Cin(1'b0), .sum(sum2), .cout(cout2), .ovfl(ovfl2));
    cla_4bit add3 (.A(A[15:12]), .B(B[15:12]), .Cin(1'b0), .sum(sum3), .cout(cout3), .ovfl(ovfl3));



    assign Sum[3:0]   = ovfl0 ? (A[3] ? 4'b1000 : 4'b0111) : sum0;
    assign Sum[7:4]   = ovfl1 ? (A[7] ? 4'b1000 : 4'b0111) : sum1;
    assign Sum[11:8]  = ovfl2 ? (A[11] ? 4'b1000 : 4'b0111) : sum2;
    assign Sum[15:12] = ovfl3 ? (A[15] ? 4'b1000 : 4'b0111) : sum3;

    assign Error = ovfl0 | ovfl1 | ovfl2 | ovfl3;

endmodule


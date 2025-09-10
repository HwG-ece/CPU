module AddSub_16bit(a, b, sub, sum, ovfl);
    input [15:0] a, b;
    input sub;
    output [15:0] sum;
    output ovfl;

    wire [15:0] comp_b;    // b is possibly complemented for subtraction
    wire [15:0] intSum;    // result before saturation
    wire cout;
    wire [15:0] true_b;    // actual value being subtracted

    // For subtraction, need to do 2's complement of b
    assign comp_b = sub ? ~b : b;
    
    // Perform addition or subtraction
    cla_16bit adder(.a(a), .b(comp_b), .cin(sub), .sum(intSum), .cout(cout)); 

    // The actual value being operated on
    assign true_b = sub ? ~b : b;

    assign ovfl = ~(a[15] ^ true_b[15]) & (intSum[15] ^ a[15]);

    assign sum = (ovfl & cout & (~intSum[15])) ? 16'h8000 : 
                    (ovfl & (~cout) & intSum[15]) ? 16'h7fff : intSum;


endmodule
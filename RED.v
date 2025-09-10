module RED (
    input [15:0]a,
    input [15:0]b,
    output [15:0]sum
    );
    

    wire [4:0] sumdh, sumcg, sumbf, sumae;
    wire [3:0] temp;
    
//layer_1
    cla_4bit U_CLA4_dh(
        .a(a[3:0]),
        .b(b[3:0]),
        .cin(1'b0),
        .sum(sumdh[3:0]),
        .cout(sumdh[4]),
        .ovfl(),
        .gg(),
        .gp()
        );

    cla_4bit U_CLA4_cg(
        .a(a[7:4]),
        .b(b[7:4]),
        .cin(1'b0),
        .sum(sumcg[3:0]),
        .cout(sumcg[4]),
        .ovfl(),
        .gg(),
        .gp()
        );

    cla_4bit U_CLA4_bf(
        .a(a[11:8]),
        .b(b[11:8]),
        .cin(1'b0),
        .sum(sumbf[3:0]),
        .cout(sumbf[4]),
        .ovfl(),
        .gg(),
        .gp()
        );

    cla_4bit U_CLA4_ae(
        .a(a[15:12]),
        .b(b[15:12]),
        .cin(1'b0),
        .sum(sumae[3:0]),
        .cout(sumae[4]),
        .ovfl(),
        .gg(),
        .gp()
        );

//layer_2
    wire [7:0]sumaebf, sumcgdh;
    wire g1, p1, g2, p2;
    wire [1:0] c1, c2;
    assign c1[1] = (g1 | (p1 & c1[0]));
    assign c2[1] = (g2 | (p2 & c2[0]));

    cla_4bit U_CLA4_aebf1(
        .a(sumae[3:0]),
        .b(sumbf[3:0]),
        .cin(1'b0),
        .sum(sumaebf[3:0]),
        .cout(c1[0]),
        .ovfl(),
        .gg(g1),
        .gp(p1)
        );

    cla_4bit U_CLA4_aebf2(
        .a({{3{1'b0}},sumae[4]}),
        .b({{3{1'b0}},sumbf[4]}),
        .cin(c1[1]),
        .sum(sumaebf[7:4]),
        .ovfl(),
        .gg(),
        .gp()
        );

    cla_4bit U_CLA4_cgdh1(
        .a(sumcg[3:0]),
        .b(sumdh[3:0]),
        .cin(1'b0),
        .sum(sumcgdh[3:0]),
        .cout(c2[0]),
        .ovfl(),
        .gg(g2),
        .gp(p2)
        );

    cla_4bit U_CLA4_cgdh2(
        .a({{3{1'b0}},sumcg[4]}),
        .b({{3{1'b0}},sumdh[4]}),
        .cin(c2[1]),
        .sum(sumcgdh[7:4]),
        .ovfl(),
        .gg(),
        .gp()
        );

//layer_3
    wire coutoutput, goutput, poutput, cinoutput;
    assign cinoutput = (goutput | (poutput & coutoutput));
    cla_4bit U_CLA4_output1(
        .a(sumaebf[3:0]),
        .b(sumcgdh[3:0]),
        .cin(1'b0),
        .sum(sum[3:0]),
        .cout(coutoutput),
        .ovfl(),
        .gg(goutput),
        .gp(poutput)
        );

    cla_4bit U_CLA4_output2(
        .a({2'b00,sumaebf[5:4]}),
        .b({2'b00,sumcgdh[5:4]}),
        .cin(cinoutput),
        .sum(sum[7:4]),
        .ovfl(),
        .gg(),
        .gp()
        );

    assign sum[15:8] = {9{sum[6]}};

endmodule
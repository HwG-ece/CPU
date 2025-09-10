module Shifter (Shift_Out, Shift_In, Shift_Val, Mode);

    input [15:0] Shift_In; 	// This is the input data to perform shift operation on
    input [3:0] Shift_Val; 	// Shift amount (used to shift the input data)
    input [1:0] Mode; 		// To indicate 00=SLL or 01=SRA 10=ROR
    output [15:0] Shift_Out; 	// Shifted output data

    wire [15:0] temp1, temp2, temp3;

    assign temp1 = (Mode == 2'b11)? Shift_In :
                    Shift_Val[0] ? 
                    (Mode == 2'b01 ? {Shift_In[15], Shift_In[15:1]} : 
                     Mode == 2'b10 ? {Shift_In[0], Shift_In[15:1]} :  
                     {Shift_In[14:0], 1'b0} ) : Shift_In;                       

    assign temp2 =  (Mode == 2'b11)? temp1 :
                    Shift_Val[1] ? 
                    (Mode == 2'b01 ? {{2{temp1[15]}}, temp1[15:2]} :  
                     Mode == 2'b10 ? {temp1[1:0], temp1[15:2]}  :  
                     {temp1[13:0], 2'b00}) : temp1;

    assign temp3 =  (Mode == 2'b11)? temp2 :
                    Shift_Val[2] ?  
                    (Mode == 2'b01 ? {{4{temp2[15]}}, temp2[15:4]} :  
                     Mode == 2'b10 ? {temp2[3:0], temp2[15:4]} :  
                     {temp2[11:0], 4'b0000}) : temp2;

    assign Shift_Out =  (Mode == 2'b11)? temp3 :
                        Shift_Val[3] ?  
                        (Mode == 2'b01 ? {{8{temp3[15]}}, temp3[15:8]} :  
                         Mode == 2'b10 ? {temp3[7:0], temp3[15:8]} :  
                         {temp3[7:0], 8'h00}) : temp3;

endmodule
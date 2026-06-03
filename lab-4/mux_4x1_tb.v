`timescale 1ns / 100ps
module mux_4x1_tb(
    
    );
    reg [3:0]i;
    reg [1:0]s;
    wire F;
    mux_4x1 mux(
    .i(i),
    .s(s),
    .F(F)
    );
    initial begin
    i = 4'b0001; s=2'b00;
    #5 i=4'b1110; s=2'b00;
    #5 i=4'b0010; s=2'b01;
    #5 i=4'b1101; s=2'b01;
    #5 i=4'b0100; s=2'b10;
    #5 i=4'b1011; s=2'b10;
    #5 i=4'b1000; s=2'b11;
    #5 i=4'b0111; s=2'b11;
    #5;
    $finish;
end
endmodule

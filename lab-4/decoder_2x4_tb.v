`timescale 1ns / 100ps
module decoder_2x4_tb(

    );
    reg [1:0]A;
    wire [3:0]D;
    
    decoder_2x4 dcd(
    .A(A),
    .D(D)
    );
    initial begin
    A = 2'b00;
    #5;
    A = 2'b01;
    #5;
    A = 2'b10;
    #5;
    A = 2'b11;
    #5;
    $finish;
    end

endmodule

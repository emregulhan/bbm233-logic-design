module circuit(
    input a,
    input b,
    input c,
    input d,
    output F
);

    wire[3:0] out1;
    decoder_2x4 dcd({b,a},out1);
    mux_4x1 mux(out1,{d,c},F);

endmodule
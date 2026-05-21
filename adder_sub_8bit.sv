// 8位补码加/减法运算器（行波进位）
module adder_sub_8bit(
    input  [7:0] a,
    input  [7:0] b,
    input        m,
    output [7:0] result,
    output       cout,
    output       overflow
);

wire [7:0] b_xor;
wire [8:0] carry;

assign b_xor = b ^ {8{m}};
assign carry[0] = m;

genvar i;
generate
    for (i = 0; i < 8; i = i + 1) begin : fa_chain
        full_adder fa(
            .a(a[i]),
            .b(b_xor[i]),
            .cin(carry[i]),
            .sum(result[i]),
            .cout(carry[i+1])
        );
    end
endgenerate

assign cout = carry[8];
assign overflow = carry[8] ^ carry[7];

endmodule

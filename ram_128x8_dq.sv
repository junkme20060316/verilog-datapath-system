// 128x8位 RAM - 分离数据端口
module ram_128x8_dq(
    input  [6:0] addr,
    input  [7:0] data,
    input        cs,
    input        we,
    input        oe,
    output [7:0] q
);

reg [7:0] mem [0:127];

always @(*) begin
    if (!cs && we)
        mem[addr] = data;
end

assign q = (!cs && !oe && !we) ? mem[addr] : 8'hzz;

endmodule

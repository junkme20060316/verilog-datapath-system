// 128x8位 ROM (实验4专用初始化: ROM[02]=12H, ROM[09]=19H)
module rom_128x8(
    input  [6:0] addr,
    input        cs,
    input        oe,
    output [7:0] data
);

reg [7:0] mem [0:127];

initial begin
    mem[7'h02] = 8'h12;
    mem[7'h09] = 8'h19;
end

assign data = (!cs && !oe) ? mem[addr] : 8'hzz;

endmodule

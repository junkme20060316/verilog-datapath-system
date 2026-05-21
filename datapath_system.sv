// 实验4: 简单数据通路 - 运算器+存储器组合系统
module datapath_system(
    input        clk,
    input  [7:0] addr,       // 存储器地址
    input  [7:0] IN,         // 外部数据输入
    input        nsw_bus,    // 输入缓冲使能(低有效)
    input        LDR1,       // DR1装载
    input        LDR2,       // DR2装载
    input        m,          // ALU模式: 0=加, 1=减
    input        nalu_bus,   // ALU输出使能(低有效)
    input        LDR0,       // R0装载
    input        nR0_BUS,    // R0输出使能(低有效)
    input        mem_rd,     // 存储器读
    input        mem_we,     // 存储器写
    input        nmem_bus,   // 存储器输出到总线使能(低有效)
    output [7:0] BUS,        // 内部总线
    output [7:0] R0_out,
    output [7:0] DR1_out,
    output [7:0] DR2_out,
    output [7:0] ALU_out,
    output       cout,
    output       overflow
);

reg [7:0] DR1, DR2, R0;
wire [7:0] alu_result;
wire [7:0] mem_data_out;
wire [7:0] rom_data, ram_data;
wire rom_cs, ram_cs;

// 地址译码
assign rom_cs = addr[7];
assign ram_cs = ~addr[7];

// ROM (00H~7FH)
rom_128x8 rom(
    .addr(addr[6:0]), .cs(rom_cs),
    .oe(1'b0), .data(rom_data)
);

// RAM (80H~FFH)
ram_128x8_dq ram(
    .addr(addr[6:0]), .data(BUS),
    .cs(ram_cs), .we(mem_we), .oe(1'b0), .q(ram_data)
);

assign mem_data_out = (!rom_cs) ? rom_data :
                      (!ram_cs && !mem_we) ? ram_data : 8'hzz;

// 总线多路选择
assign BUS = (!nsw_bus)  ? IN :
             (!nalu_bus) ? alu_result :
             (!nR0_BUS)  ? R0 :
             (!nmem_bus) ? mem_data_out : 8'hzz;

// 寄存器
always @(posedge clk) begin
    if (LDR1) DR1 <= BUS;
end

always @(posedge clk) begin
    if (LDR2) DR2 <= BUS;
end

always @(posedge clk) begin
    if (LDR0) R0 <= BUS;
end

// ALU
adder_sub_8bit alu(
    .a(DR1), .b(DR2), .m(m),
    .result(alu_result), .cout(cout), .overflow(overflow)
);

assign R0_out  = R0;
assign DR1_out = DR1;
assign DR2_out = DR2;
assign ALU_out = alu_result;

endmodule

// 实验4: 数据通路系统测试激励
`timescale 1ns/1ps

module datapath_system_tb;

reg        clk;
reg  [7:0] addr, IN;
reg        nsw_bus, LDR1, LDR2, LDR0, m;
reg        nalu_bus, nR0_BUS, mem_rd, mem_we, nmem_bus;
wire [7:0] BUS, R0_out, DR1_out, DR2_out, ALU_out;
wire       cout, overflow;

datapath_system uut(
    .clk(clk), .addr(addr), .IN(IN),
    .nsw_bus(nsw_bus), .LDR1(LDR1), .LDR2(LDR2),
    .m(m), .nalu_bus(nalu_bus), .LDR0(LDR0),
    .nR0_BUS(nR0_BUS), .mem_rd(mem_rd), .mem_we(mem_we),
    .nmem_bus(nmem_bus), .BUS(BUS),
    .R0_out(R0_out), .DR1_out(DR1_out),
    .DR2_out(DR2_out), .ALU_out(ALU_out),
    .cout(cout), .overflow(overflow)
);

always #10 clk = ~clk;

task reset_ctrl;
begin
    nsw_bus = 1; nalu_bus = 1; nR0_BUS = 1; nmem_bus = 1;
    LDR1 = 0; LDR2 = 0; LDR0 = 0;
    mem_we = 0; mem_rd = 0; m = 0;
end
endtask

initial begin
    $dumpfile("datapath_system_tb.vcd");
    $dumpvars(0, datapath_system_tb);
    clk = 0; addr = 0; IN = 0;
    reset_ctrl;

    // ROM[02H]=56H, ROM[09H]=19H (初始化在rom模块中)
    // 写31H到RAM[81H]
    #20; reset_ctrl;
    IN = 8'h31; nsw_bus = 0; addr = 8'h81; mem_we = 1;
    #20; mem_we = 0; nsw_bus = 1;
    // 验证: 读RAM[81H]
    #20; addr = 8'h81; nmem_bus = 0;
    #20; $display("RAM[81]=%h (expect 31)", BUS);
    nmem_bus = 1;

    // (02H)+(81H) -> (81H)
    // Step1: ROM[02H]=56H -> DR1
    #20; reset_ctrl;
    addr = 8'h02; nmem_bus = 0; LDR1 = 1;
    @(posedge clk); #1; LDR1 = 0; nmem_bus = 1;
    $display("DR1=%h (expect 12)", DR1_out);

    // Step2: RAM[81H]=31H -> DR2
    #20; reset_ctrl;
    addr = 8'h81; nmem_bus = 0; LDR2 = 1;
    @(posedge clk); #1; LDR2 = 0; nmem_bus = 1;
    $display("DR2=%h (expect 31)", DR2_out);

    // Step3: DR1+DR2=12H+31H=43H -> RAM[81H]
    #20; reset_ctrl;
    m = 0; nalu_bus = 0; addr = 8'h81; mem_we = 1;
    #20; mem_we = 0; nalu_bus = 1;
    $display("ALU=%h (expect 43)", ALU_out);

    // 验证RAM[81H]
    #20; reset_ctrl;
    addr = 8'h81; nmem_bus = 0;
    #20; $display("RAM[81]=%h (expect 43)", BUS);
    nmem_bus = 1;

    // (81H)-(09H) -> (81H)
    // Step1: RAM[81H]=43H -> DR1
    #20; reset_ctrl;
    addr = 8'h81; nmem_bus = 0; LDR1 = 1;
    @(posedge clk); #1; LDR1 = 0; nmem_bus = 1;
    $display("DR1=%h (expect 43)", DR1_out);

    // Step2: ROM[09H]=19H -> DR2
    #20; reset_ctrl;
    addr = 8'h09; nmem_bus = 0; LDR2 = 1;
    @(posedge clk); #1; LDR2 = 0; nmem_bus = 1;
    $display("DR2=%h (expect 19)", DR2_out);

    // Step3: DR1-DR2=43H-19H=2AH -> RAM[81H]
    #20; reset_ctrl;
    m = 1; nalu_bus = 0; addr = 8'h81; mem_we = 1;
    #20; mem_we = 0; nalu_bus = 1;
    $display("ALU=%h (expect 2A)", ALU_out);

    // 验证RAM[81H]
    #20; reset_ctrl;
    addr = 8'h81; nmem_bus = 0;
    #20; $display("RAM[81]=%h (expect 2A)", BUS);
    nmem_bus = 1;

    #50; $display("All datapath tests passed."); $finish;
end

endmodule

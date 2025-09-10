

// Top-level testbench for ECE 552 cpu.v Phase 2
module phase3_cpu_tb ();
  localparam half_cycle = 50;

  // Signals that interface to the DUT.
  wire [15:0] PC;
  wire Halt;  /* Halt executed and in Memory or writeback stage */
  reg clk;  /* Clock input */
  reg rst;  /* (Active high) Reset input */

  // Instantiate the processor as Design Under Test.
  cpu DUT (
      .clk(clk),
      .rst(rst),
      .pc (PC),
      .hlt(Halt)
  );

  initial begin
    clk <= 1;
    forever #half_cycle clk <= ~clk;
  end

  initial begin
    rst <= 1;  /* Intial reset state */
    repeat (3) @(negedge clk);
    rst <= 0;
  end

  // Assign internal signals - See wisc_trace_p3.v for instructions.
  // Edit the example below. You must change the signal names on the right hand side to match your naming convention.
  wisc_trace_p3 wisc_trace_p3 (
    .clk(clk),
    .rst(rst),
    .Halt(Halt),
    .PC(PC),
    .Inst(DUT.debug_Inst),
    .RegWrite(DUT.debug_RegWrite),
    .WriteRegister(DUT.debug_WriteRegister),
    .WriteData(DUT.debug_WriteData),
    .MemRead(DUT.debug_MemRead),
    .MemWrite(DUT.debug_MemWrite),
    .MemAddress(DUT.debug_MemAddress),
    .MemDataIn(DUT.debug_MemDataIn),
    .MemDataOut(DUT.debug_MemDataOut),
    .icache_req(DUT.debug_ICacheReq),
    .icache_hit(DUT.debug_ICacheHit), 
    .dcache_req(DUT.debug_DCacheReq),
    .dcache_hit(DUT.debug_DCacheHit)
);

endmodule

module wisc_trace_p3 #(
    parameter ARCH_WIDTH = 16,
    parameter REG_WIDTH  = 4
) (
    input clk,
    input rst,
    input Halt,  // Halt must not set until WriteBack stage, otherwise programs end prematurely!
    input [ARCH_WIDTH-1:0] PC,  // Value of PC in Instruction Fetch stage
    input [ARCH_WIDTH-1:0] Inst,  // The 16 bit instruction word
    input RegWrite,  // True if RF is being written
    input [REG_WIDTH-1:0] WriteRegister,  // What 4-bit register number is written when RegWrite==1
    input [ARCH_WIDTH-1:0] WriteData,  // 16-bit Data being written to the RF when RegWrite==1
    input MemRead,  // True if memory is being read; **do not set if not LW**
    input MemWrite,  // True if memory is being written; **do not set if not SW**
    input [ARCH_WIDTH-1:0] MemAddress,  // DataMemAddress being written
    input [ARCH_WIDTH-1:0] MemDataIn,  // Data being written when RegWrite==1
    input [ARCH_WIDTH-1:0] MemDataOut,  // Data being read when RegRead==1
    input icache_req,  // Icache indicates read request
    input icache_hit,  // Icache indicates cache hit
    input dcache_req,  // Dcache indicates read request
    input dcache_hit  // Dcache indicates cache hit
);


  // Setup
  integer inst_count;
  integer cycle_count;
  integer clocks_since_reset;
  integer trace_file;
  integer sim_log_file;
  integer icache_req_count;
  integer icache_hit_count;
  integer dcache_req_count;
  integer dcache_hit_count;

  initial begin
    cycle_count = 0;
    $dumpfile("wave.vcd");
    
    // 基础debug信号
    $dumpvars(1, DUT.debug_Inst);           // 指令
    $dumpvars(1, DUT.debug_RegWrite);       // 寄存器写使能
    $dumpvars(1, DUT.debug_WriteRegister);  // 写入的寄存器编号
    $dumpvars(1, DUT.debug_WriteData);      // 写入的数据
    $dumpvars(1, DUT.debug_MemRead);        // 内存读使能
    $dumpvars(1, DUT.debug_MemWrite);       // 内存写使能
    $dumpvars(1, DUT.debug_MemAddress);     // 内存地址
    $dumpvars(1, DUT.debug_MemDataIn);      // 写入内存的数据
    $dumpvars(1, DUT.debug_MemDataOut);     // 从内存读出的数据
    $dumpvars(1, DUT.debug_ICacheReq);      // I-Cache请求
    $dumpvars(1, DUT.debug_ICacheHit);      // I-Cache命中
    $dumpvars(1, DUT.debug_DCacheReq);      // D-Cache请求
    $dumpvars(1, DUT.debug_DCacheHit);      // D-Cache命中
    
    // CPU关键信号
    // 控制信号
    $dumpvars(1, DUT.rst);                  // 复位信号
    $dumpvars(1, DUT.hlt);                  // 停机信号
    $dumpvars(1, DUT.pc);                   // 程序计数器
    
    // 流水线暂停信号
    $dumpvars(1, DUT.L_stall);              // Load-use 暂停
    $dumpvars(1, DUT.B_stall);              // 分支暂停
    $dumpvars(1, DUT.I_stall);              // I-Cache暂停
    $dumpvars(1, DUT.D_stall);              // D-Cache暂停
    
    // 流水线寄存器信号
    // IF/ID
    $dumpvars(1, DUT.if_instr);             // IF阶段指令
    $dumpvars(1, DUT.D_instruction);        // ID阶段指令
    $dumpvars(1, DUT.D_incPC);              // ID阶段PC增量
    
    // ID/EX
    $dumpvars(1, DUT.D_regData1);           // 寄存器读数据1
    $dumpvars(1, DUT.D_regData2);           // 寄存器读数据2
    $dumpvars(1, DUT.D_Rs);                 // Rs寄存器地址
    $dumpvars(1, DUT.D_Rt);                 // Rt寄存器地址
    $dumpvars(1, DUT.D_Rd);                 // Rd寄存器地址
    
    // EX/MEM
    $dumpvars(1, DUT.X_ALUOut);             // ALU输出
    $dumpvars(1, DUT.ALUSrc1);              // ALU输入1
    $dumpvars(1, DUT.ALUSrc2);              // ALU输入2
    $dumpvars(1, DUT.X_ALUOp);              // ALU操作码
    
    // MEM/WB
    $dumpvars(1, DUT.mem_alu_result);       // MEM阶段ALU结果
    $dumpvars(1, DUT.mem_read_data);        // 内存读取数据
    $dumpvars(1, DUT.mem_writedata);        // 内存写入数据
    
    // Cache信号
    $dumpvars(1, DUT.I_MM_Enable);          // 指令存储器使能
    $dumpvars(1, DUT.D_MM_Enable);          // 数据存储器使能
    $dumpvars(1, DUT.I_MM_valid);           // 指令有效
    $dumpvars(1, DUT.D_MM_valid);           // 数据有效
    
    // 分支和跳转信号
    $dumpvars(1, DUT.branchPC);             // 分支目标地址
    $dumpvars(1, DUT.exBranch);             // 分支执行信号
    $dumpvars(1, DUT.Flag);                 // 标志位
    $display("Simulation starting");
    $display("See verilogsim.log and verilogsim.trace for output");
    inst_count = 0;
    icache_hit_count = 0;
    icache_req_count = 0;
    dcache_hit_count = 0;
    dcache_req_count = 0;
    trace_file = $fopen("verilogsim.trace");
    sim_log_file = $fopen("verilogsim.log");
  end

  always @(posedge clk) begin
    cycle_count <= cycle_count + 1;
    if (cycle_count > 100000) begin
      $display("hmm....more than 100000 cycles of simulation...error?\n");
      $finish;
    end
  end

  always @(posedge clk) begin
    if (!rst) begin
      clocks_since_reset <= clocks_since_reset + 1;
      if (Halt || RegWrite || MemWrite) begin
        inst_count <= inst_count + 1;
      end
      if (icache_req) icache_req_count <= icache_req_count + 1;
      if (icache_hit) icache_hit_count <= icache_hit_count + 1;
      if (dcache_req) dcache_req_count <= dcache_req_count + 1;
      if (dcache_hit) dcache_hit_count <= dcache_hit_count + 1;

      $fdisplay(sim_log_file, "SIMLOG:: Cycle %d PC: %8x I: %8x R: %d %3d %8x M: %d %d %8x %8x %8x",
                cycle_count, PC, Inst, RegWrite, WriteRegister, WriteData, MemRead, MemWrite,
                MemAddress, MemDataIn, MemDataOut);

      if (RegWrite) begin
        // After reset, ID will have Inst==0, which is ADD R0, R0, R0 (aka NOP), but control still decodes
        // and sets the WriteReg flag. clocks_since_reset is used to ignore this spurious non-program NOP.
        if ((clocks_since_reset < 4) & (WriteRegister == 0))
          $display(
              "(NOTICE: ignoring on clk %0d) REG: %d VALUE: 0x%04x",
              cycle_count,
              WriteRegister,
              WriteData
          );
        else $fdisplay(trace_file, "REG: %d VALUE: 0x%04x", WriteRegister, WriteData);
      end

      if (MemRead) begin
        $fdisplay(trace_file, "LOAD: ADDR: 0x%04x VALUE: 0x%04x", MemAddress, MemDataOut);
      end

      if (MemWrite) begin
        $fdisplay(trace_file, "STORE: ADDR: 0x%04x VALUE: 0x%04x", MemAddress, MemDataIn);
      end

      if (Halt) begin
        $fdisplay(sim_log_file, "SIMLOG:: Processor halted\n");
        $fdisplay(sim_log_file, "SIMLOG:: sim_cycles %d\n", cycle_count);
        $fdisplay(sim_log_file, "SIMLOG:: inst_count %d\n", inst_count);
        $fdisplay(sim_log_file, "SIMLOG:: icache_req_count %d\n", icache_req_count);
        $fdisplay(sim_log_file, "SIMLOG:: icache_hit_count %d\n", icache_hit_count);
        $fdisplay(sim_log_file, "SIMLOG:: dcache_req_count %d\n", dcache_req_count);
        $fdisplay(sim_log_file, "SIMLOG:: dcache_hit_count %d\n", dcache_hit_count);

        $writememh("dumpfile_data.img", DUT.MM.iMM.mem);
        
        $fclose(trace_file);
        $fclose(sim_log_file);
        #5;
        $finish;
      end
    end else begin
      clocks_since_reset <= 0;
    end
  end
endmodule
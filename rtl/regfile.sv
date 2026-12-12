// Register file: 32 x 32-bit registers, 2 read ports, 1 write port.
// Reads are combinational, the write happens on the rising clock edge.
// x0 always reads as 0.
module regfile (
  input  logic        clk,
  input  logic        we,        // write enable
  input  logic [4:0]  rs1_addr,  // read port 1 address
  input  logic [4:0]  rs2_addr,  // read port 2 address
  input  logic [4:0]  rd_addr,   // write address
  input  logic [31:0] rd_data,   // write data
  output logic [31:0] rs1_data,  // read port 1 data
  output logic [31:0] rs2_data   // read port 2 data
);

  // declare the storage array (32 entries, 32 bits each)
logic [31:0] regs [32];


  // write port, clocked (always_ff, non-blocking <=)
  //write only when we is set (and decide how x0 is handled)
  always_ff @(posedge clk)
  begin
    if (we==1 && (rd_addr!=0))
    begin
      regs[rd_addr] <= rd_data;
     end
  end
  
  

  // read ports, combinational (no clock)
  //       reading address 0 must give 0
    assign rs1_data = (rs1_addr==0) ? 32'd0: regs[rs1_addr];
    assign rs2_data = (rs2_addr==0) ? 32'd0: regs[rs2_addr];

endmodule

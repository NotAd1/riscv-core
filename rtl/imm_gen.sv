// Immediate generator: rebuilds the immediate from the instruction bits
// and sign-extends it to 32 bits. The decoder chooses the format.
// The sign bit is always instr[31], in every format.
module imm_gen (
  input  logic [31:0] instr,    // the whole instruction
  input  logic [2:0]  imm_sel,  // format: 0=I, 1=S, 2=B, 3=U, 4=J
  output logic [31:0] imm       // the 32-bit immediate
);

  always_comb begin
    case (imm_sel)

      3'd0: imm = {{20{instr[31]}}, instr[31:20]};

      3'd1: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

      3'd2: imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8],1'b0};

      3'd3: imm = {instr[31:12], {12{1'b0}}};

      3'd4:imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

     default: imm=0;

    endcase
  end

endmodule

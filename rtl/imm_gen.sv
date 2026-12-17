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
      // I-type (addi, lw, jalr): imm[11:0] = instr[31:20]
      3'd0: imm = {{20{instr[31]}}, instr[31:20]};

      // S-type (sw): imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
      3'd1: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

      // B-type (beq, bne):  imm[12] = instr[31], imm[11] = instr[7],
      //                     imm[10:5] = instr[30:25], imm[4:1] = instr[11:8], imm[0] = 0
      3'd2: imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8],1'b0};

      // U-type (lui, auipc): imm[31:12] = instr[31:12], imm[11:0] = 0

      3'd3: imm = {instr[31:12], {12{1'b0}}};

      //  J-type (jal):       imm[20] = instr[31], imm[19:12] = instr[19:12],
      //                      imm[11] = instr[20], imm[10:1] = instr[30:21], imm[0] = 0

      3'd4:imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

      //  default
     default: imm=0;

    endcase
  end

endmodule

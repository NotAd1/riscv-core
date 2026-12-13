
module regfile_formal (
  input logic        clk,
  input logic        we,
  input logic [4:0]  rs1_addr,
  input logic [4:0]  rs2_addr,
  input logic [4:0]  rd_addr,
  input logic [31:0] rd_data
);

  logic [31:0] rs1_data;
  logic [31:0] rs2_data;

   regfile DUT (
    .clk(clk),
    .we(we),
    .rs1_data(rs1_data),
    .rs2_data(rs2_data),
    .rs1_addr(rs1_addr),
    .rs2_addr(rs2_addr),
    .rd_addr(rd_addr),
    .rd_data(rd_data)

  );


// prop 1
  always @(posedge clk) begin
  if (rs1_addr==0) begin
    assert (rs1_data==0);
  end
  if (rs2_addr==0) begin
    assert (rs2_data==0);
  end
end

// prop 2

always @(posedge clk) begin
  if(rs1_addr==rs2_addr) begin
    assert (rs1_data==rs2_data);
  end
end

// prop 3
logic past_valid=0;
always @(posedge clk) past_valid<=1;
// we need this cause in cycle 0 we should not use past_valid cause there isn't

always @(posedge clk) begin
  if($past(we==1) && $past(rd_addr!=0) && rs1_addr==$past(rd_addr) &&past_valid)
  assert( rs1_data == $past(rd_data) );
end
always @(posedge clk) begin
  if($past(we==1) && $past(rd_addr!=0) && rs2_addr==$past(rd_addr)&& past_valid)
  assert( rs2_data == $past(rd_data) );
end

//prop 4

always @(posedge clk) begin
  if(past_valid && $past(we==0) && $past(rs1_addr)==rs1_addr)
  begin
    assert (rs1_data==$past(rs1_data));
  end
  if(past_valid && $past(we==0) && $past(rs2_addr)==rs2_addr)
  begin
    assert (rs2_data==$past(rs2_data));
  end
end
  // prop 5

  always @(posedge clk) begin
    
    if(past_valid && $past(we==1) && $past(rd_addr)!=rs1_addr && $past(rs1_addr)==rs1_addr )
    assert ( rs1_data==$past(rs1_data));
    if(past_valid && $past(we==1) && $past(rd_addr)!=rs2_addr && $past(rs2_addr)==rs2_addr)
    assert ( rs2_data==$past(rs2_data));
  end


endmodule

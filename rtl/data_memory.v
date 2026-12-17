module data_memory (
    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    input  wire [2:0]  funct3,


output reg  [31:0] read_data
);

reg [31:0] memory [0:255];

integer i;

initial begin
for (i = 0; i < 256; i = i + 1)
memory[i] = 32'b0;
end

// Store byte, halfword or word
always @(posedge clk) begin
if (mem_write && address[31:10] == 0) begin

case (funct3)

3'b000: begin
case (address[1:0])
2'b00: memory[address[9:2]][7:0]   <= write_data[7:0];
2'b01: memory[address[9:2]][15:8]  <= write_data[7:0];
2'b10: memory[address[9:2]][23:16] <= write_data[7:0];
2'b11: memory[address[9:2]][31:24] <= write_data[7:0];
endcase
end

3'b001: begin
if (address[0] == 0) begin
if (address[1] == 0)
memory[address[9:2]][15:0] <= write_data[15:0];
else
memory[address[9:2]][31:16] <= write_data[15:0];
end
end

3'b010: begin
if (address[1:0] == 2'b00)
memory[address[9:2]] <= write_data;
end

default: begin
end

endcase
end
end

// Load byte, halfword or word
always @(*) begin

read_data = 32'b0;

if (mem_read && address[31:10] == 0) begin

case (funct3)

3'b000: begin
case (address[1:0])
2'b00: read_data = {{24{memory[address[9:2]][7]}}, memory[address[9:2]][7:0]};
2'b01: read_data = {{24{memory[address[9:2]][15]}}, memory[address[9:2]][15:8]};
2'b10: read_data = {{24{memory[address[9:2]][23]}}, memory[address[9:2]][23:16]};
2'b11: read_data = {{24{memory[address[9:2]][31]}}, memory[address[9:2]][31:24]};
endcase
end

3'b001: begin
if (address[0] == 0) begin
if (address[1] == 0)
read_data = {{16{memory[address[9:2]][15]}}, memory[address[9:2]][15:0]};
else
read_data = {{16{memory[address[9:2]][31]}}, memory[address[9:2]][31:16]};
end
end

3'b010: begin
if (address[1:0] == 2'b00)
read_data = memory[address[9:2]];
end

3'b100: begin
case (address[1:0])
2'b00: read_data = {24'b0, memory[address[9:2]][7:0]};
2'b01: read_data = {24'b0, memory[address[9:2]][15:8]};
2'b10: read_data = {24'b0, memory[address[9:2]][23:16]};
2'b11: read_data = {24'b0, memory[address[9:2]][31:24]};
endcase
end

3'b101: begin
if (address[0] == 0) begin
if (address[1] == 0)
read_data = {16'b0, memory[address[9:2]][15:0]};
else
read_data = {16'b0, memory[address[9:2]][31:16]};
end
end

default: read_data = 32'b0;

endcase
end
end

endmodule
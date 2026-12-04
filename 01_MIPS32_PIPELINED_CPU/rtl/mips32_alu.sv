`timescale 1ns/1ps

module mips32_alu (
    input  logic [3:0]  operation_i,
    input  logic [31:0] operand_a_i,
    input  logic [31:0] operand_b_i,
    output logic [31:0] result_o,
    output logic        overflow_o
);
    localparam logic [3:0] ALU_ADD = 4'd0;
    localparam logic [3:0] ALU_SUB = 4'd1;
    localparam logic [3:0] ALU_AND = 4'd2;
    localparam logic [3:0] ALU_OR  = 4'd3;
    localparam logic [3:0] ALU_XOR = 4'd4;
    localparam logic [3:0] ALU_NOR = 4'd5;
    localparam logic [3:0] ALU_SLT = 4'd6;
    localparam logic [3:0] ALU_SLL = 4'd7;
    localparam logic [3:0] ALU_SRL = 4'd8;
    localparam logic [3:0] ALU_SRA = 4'd9;

    always @* begin
        result_o = 32'b0;
        overflow_o = 1'b0;
        case (operation_i)
            ALU_ADD: begin
                result_o = operand_a_i + operand_b_i;
                overflow_o = (~(operand_a_i[31] ^ operand_b_i[31])) &&
                             (result_o[31] ^ operand_a_i[31]);
            end
            ALU_SUB: begin
                result_o = operand_a_i - operand_b_i;
                overflow_o = (operand_a_i[31] ^ operand_b_i[31]) &&
                             (result_o[31] ^ operand_a_i[31]);
            end
            ALU_AND: result_o = operand_a_i & operand_b_i;
            ALU_OR:  result_o = operand_a_i | operand_b_i;
            ALU_XOR: result_o = operand_a_i ^ operand_b_i;
            ALU_NOR: result_o = ~(operand_a_i | operand_b_i);
            ALU_SLT:
                result_o =
                    ($signed(operand_a_i) < $signed(operand_b_i))
                    ? 32'd1 : 32'd0;
            ALU_SLL: result_o = operand_b_i << operand_a_i[4:0];
            ALU_SRL: result_o = operand_b_i >> operand_a_i[4:0];
            ALU_SRA: result_o = $signed(operand_b_i) >>> operand_a_i[4:0];
            default: result_o = 32'b0;
        endcase
    end
endmodule

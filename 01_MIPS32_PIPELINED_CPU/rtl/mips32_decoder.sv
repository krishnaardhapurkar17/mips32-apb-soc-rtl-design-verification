`timescale 1ns/1ps

module mips32_decoder (
    input  logic [31:0] instruction_i,
    output logic        uses_rs_o,
    output logic        uses_rt_o,
    output logic        register_write_o,
    output logic        destination_is_rd_o,
    output logic        memory_read_o,
    output logic        memory_write_o,
    output logic        branch_equal_o,
    output logic        branch_not_equal_o,
    output logic        alu_uses_immediate_o,
    output logic        immediate_zero_extend_o,
    output logic        check_overflow_o,
    output logic        illegal_instruction_o,
    output logic        jump_o,
    output logic        jump_register_o,
    output logic        link_register_o,
    output logic [3:0]  alu_operation_o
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
        uses_rs_o = 1'b0;
        uses_rt_o = 1'b0;
        register_write_o = 1'b0;
        destination_is_rd_o = 1'b0;
        memory_read_o = 1'b0;
        memory_write_o = 1'b0;
        branch_equal_o = 1'b0;
        branch_not_equal_o = 1'b0;
        alu_uses_immediate_o = 1'b0;
        immediate_zero_extend_o = 1'b0;
        check_overflow_o = 1'b0;
        illegal_instruction_o = 1'b1;
        jump_o = 1'b0;
        jump_register_o = 1'b0;
        link_register_o = 1'b0;
        alu_operation_o = ALU_ADD;

        if (instruction_i == 32'b0) begin
            illegal_instruction_o = 1'b0;
        end else begin
            case (instruction_i[31:26])
                6'h00: begin
                    uses_rs_o = 1'b1;
                    uses_rt_o = 1'b1;
                    register_write_o = 1'b1;
                    destination_is_rd_o = 1'b1;
                    case (instruction_i[5:0])
                        6'h20: begin
                            alu_operation_o = ALU_ADD;
                            check_overflow_o = 1'b1;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h22: begin
                            alu_operation_o = ALU_SUB;
                            check_overflow_o = 1'b1;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h21: begin
                            alu_operation_o = ALU_ADD;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h23: begin
                            alu_operation_o = ALU_SUB;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h24: begin
                            alu_operation_o = ALU_AND;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h25: begin
                            alu_operation_o = ALU_OR;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h26: begin
                            alu_operation_o = ALU_XOR;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h27: begin
                            alu_operation_o = ALU_NOR;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h2A: begin
                            alu_operation_o = ALU_SLT;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h00: begin
                            uses_rs_o = 1'b0;
                            uses_rt_o = 1'b1;
                            alu_operation_o = ALU_SLL;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h02: begin
                            uses_rs_o = 1'b0;
                            uses_rt_o = 1'b1;
                            alu_operation_o = ALU_SRL;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h03: begin
                            uses_rs_o = 1'b0;
                            uses_rt_o = 1'b1;
                            alu_operation_o = ALU_SRA;
                            illegal_instruction_o = 1'b0;
                        end
                        6'h08: begin
                            uses_rs_o = 1'b1;
                            uses_rt_o = 1'b0;
                            register_write_o = 1'b0;
                            destination_is_rd_o = 1'b0;
                            jump_register_o = 1'b1;
                            illegal_instruction_o = 1'b0;
                        end
                        default: begin
                        end
                    endcase
                end
                6'h08: begin
                    uses_rs_o = 1'b1;
                    register_write_o = 1'b1;
                    alu_uses_immediate_o = 1'b1;
                    check_overflow_o = 1'b1;
                    illegal_instruction_o = 1'b0;
                end
                6'h0C: begin
                    uses_rs_o = 1'b1;
                    register_write_o = 1'b1;
                    alu_uses_immediate_o = 1'b1;
                    immediate_zero_extend_o = 1'b1;
                    alu_operation_o = ALU_AND;
                    illegal_instruction_o = 1'b0;
                end
                6'h0D: begin
                    uses_rs_o = 1'b1;
                    register_write_o = 1'b1;
                    alu_uses_immediate_o = 1'b1;
                    immediate_zero_extend_o = 1'b1;
                    alu_operation_o = ALU_OR;
                    illegal_instruction_o = 1'b0;
                end
                6'h0A: begin
                    uses_rs_o = 1'b1;
                    register_write_o = 1'b1;
                    alu_uses_immediate_o = 1'b1;
                    alu_operation_o = ALU_SLT;
                    illegal_instruction_o = 1'b0;
                end
                6'h0E: begin
                    uses_rs_o = 1'b1;
                    register_write_o = 1'b1;
                    alu_uses_immediate_o = 1'b1;
                    immediate_zero_extend_o = 1'b1;
                    alu_operation_o = ALU_XOR;
                    illegal_instruction_o = 1'b0;
                end
                6'h23: begin
                    uses_rs_o = 1'b1;
                    register_write_o = 1'b1;
                    memory_read_o = 1'b1;
                    alu_uses_immediate_o = 1'b1;
                    illegal_instruction_o = 1'b0;
                end
                6'h2B: begin
                    uses_rs_o = 1'b1;
                    uses_rt_o = 1'b1;
                    memory_write_o = 1'b1;
                    alu_uses_immediate_o = 1'b1;
                    illegal_instruction_o = 1'b0;
                end
                6'h04: begin
                    uses_rs_o = 1'b1;
                    uses_rt_o = 1'b1;
                    branch_equal_o = 1'b1;
                    alu_operation_o = ALU_SUB;
                    illegal_instruction_o = 1'b0;
                end
                6'h05: begin
                    uses_rs_o = 1'b1;
                    uses_rt_o = 1'b1;
                    branch_not_equal_o = 1'b1;
                    alu_operation_o = ALU_SUB;
                    illegal_instruction_o = 1'b0;
                end
                6'h02: begin
                    jump_o = 1'b1;
                    illegal_instruction_o = 1'b0;
                end
                6'h03: begin
                    jump_o = 1'b1;
                    link_register_o = 1'b1;
                    register_write_o = 1'b1;
                    illegal_instruction_o = 1'b0;
                end
                default: begin
                end
            endcase
        end
    end
endmodule

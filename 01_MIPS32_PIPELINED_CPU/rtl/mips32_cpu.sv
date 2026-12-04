`timescale 1ns/1ps

module mips32_cpu #(
    parameter logic [31:0] RESET_PC = 32'b0
) (
    input  logic        PCLK,
    input  logic        PRESETn,
    output logic [31:0] imem_address_o,
    input  logic [31:0] imem_instruction_i,
    output logic        dmem_valid_o,
    output logic        dmem_write_o,
    output logic [31:0] dmem_address_o,
    output logic [31:0] dmem_write_data_o,
    input  logic [31:0] dmem_read_data_i,
    input  logic        dmem_ready_i,
    input  logic        dmem_error_i,
    output logic        halted_o,
    output logic [2:0]  exception_code_o,
    output logic        commit_valid_o,
    output logic [31:0] commit_pc_o,
    output logic [31:0] commit_instruction_o,
    output logic        commit_register_write_o,
    output logic [4:0]  commit_register_o,
    output logic [31:0] commit_register_data_o,
    output logic        commit_memory_write_o,
    output logic [31:0] commit_memory_address_o,
    output logic [31:0] commit_memory_data_o,
    output logic        debug_load_stall_o,
    output logic        debug_branch_flush_o
);
    localparam logic [3:0] ALU_ADD = 4'd0;

    logic [31:0] program_counter;

    logic        ifid_valid;
    logic [31:0] ifid_pc;
    logic [31:0] ifid_instruction;

    logic decode_uses_rs;
    logic decode_uses_rt;
    logic decode_register_write;
    logic decode_destination_is_rd;
    logic decode_memory_read;
    logic decode_memory_write;
    logic decode_branch_equal;
    logic decode_branch_not_equal;
    logic decode_alu_uses_immediate;
    logic decode_immediate_zero_extend;
    logic decode_check_overflow;
    logic decode_illegal;
    logic decode_jump;
    logic decode_jump_register;
    logic decode_link_register;
    logic [3:0] decode_alu_operation;
    logic [31:0] register_read_a;
    logic [31:0] register_read_b;
    logic [31:0] decode_operand_a;
    logic [31:0] decode_operand_b;
    logic load_use_stall;

    logic        idex_valid;
    logic [31:0] idex_pc;
    logic [31:0] idex_instruction;
    logic [4:0]  idex_rs;
    logic [4:0]  idex_rt;
    logic [4:0]  idex_rd;
    logic [31:0] idex_operand_a;
    logic [31:0] idex_operand_b;
    logic [31:0] idex_immediate;
    logic [3:0]  idex_alu_operation;
    logic        idex_alu_uses_immediate;
    logic        idex_register_write;
    logic        idex_destination_is_rd;
    logic        idex_memory_read;
    logic        idex_memory_write;
    logic        idex_branch_equal;
    logic        idex_branch_not_equal;
    logic        idex_check_overflow;
    logic        idex_illegal;
    logic        idex_jump;
    logic        idex_jump_register;
    logic        idex_link_register;

    logic [31:0] execute_operand_a;
    logic [31:0] execute_operand_b_register;
    logic [31:0] execute_operand_b;
    logic [31:0] execute_result;
    logic execute_overflow;
    logic [4:0] execute_destination;
    logic branch_taken;
    logic [31:0] branch_target;
    logic [31:0] jump_target;
    logic [3:0]  jump_region;
    logic        jump_taken;
    logic execute_alignment_error;
    logic execute_exception;
    logic [2:0] execute_exception_code;

    logic        exmem_valid;
    logic [31:0] exmem_pc;
    logic [31:0] exmem_instruction;
    logic        exmem_register_write;
    logic [4:0]  exmem_destination;
    logic        exmem_memory_read;
    logic        exmem_memory_write;
    logic [31:0] exmem_alu_result;
    logic [31:0] exmem_store_data;

    logic data_memory_operation;
    logic data_memory_stall;
    logic data_memory_exception;

    logic        memwb_valid;
    logic [31:0] memwb_pc;
    logic [31:0] memwb_instruction;
    logic        memwb_register_write;
    logic [4:0]  memwb_destination;
    logic [31:0] memwb_register_data;
    logic        memwb_memory_write;
    logic [31:0] memwb_memory_address;
    logic [31:0] memwb_memory_data;

    assign imem_address_o = program_counter;
    assign dmem_valid_o = exmem_valid &&
                          (exmem_memory_read || exmem_memory_write);
    assign dmem_write_o = exmem_memory_write;
    assign dmem_address_o = exmem_alu_result;
    assign dmem_write_data_o = exmem_store_data;
    assign data_memory_operation = dmem_valid_o;
    assign data_memory_stall = data_memory_operation && !dmem_ready_i;
    assign data_memory_exception = data_memory_operation &&
                                   dmem_ready_i && dmem_error_i;
    assign halted_o = halted_state;
    assign exception_code_o = exception_state;

    logic halted_state;
    logic [2:0] exception_state;

    mips32_decoder decoder (
        .instruction_i(ifid_instruction),
        .uses_rs_o(decode_uses_rs),
        .uses_rt_o(decode_uses_rt),
        .register_write_o(decode_register_write),
        .destination_is_rd_o(decode_destination_is_rd),
        .memory_read_o(decode_memory_read),
        .memory_write_o(decode_memory_write),
        .branch_equal_o(decode_branch_equal),
        .branch_not_equal_o(decode_branch_not_equal),
        .alu_uses_immediate_o(decode_alu_uses_immediate),
        .immediate_zero_extend_o(decode_immediate_zero_extend),
        .check_overflow_o(decode_check_overflow),
        .illegal_instruction_o(decode_illegal),
        .jump_o(decode_jump),
        .jump_register_o(decode_jump_register),
        .link_register_o(decode_link_register),
        .alu_operation_o(decode_alu_operation)
    );

    mips32_regfile register_file (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .read_address_a_i(ifid_instruction[25:21]),
        .read_address_b_i(ifid_instruction[20:16]),
        .read_data_a_o(register_read_a),
        .read_data_b_o(register_read_b),
        .write_enable_i(memwb_valid && memwb_register_write),
        .write_address_i(memwb_destination),
        .write_data_i(memwb_register_data)
    );

    always @* begin
        decode_operand_a = register_read_a;
        decode_operand_b = register_read_b;
        if (memwb_valid && memwb_register_write &&
            memwb_destination != 5'd0 &&
            memwb_destination == ifid_instruction[25:21])
            decode_operand_a = memwb_register_data;
        if (memwb_valid && memwb_register_write &&
            memwb_destination != 5'd0 &&
            memwb_destination == ifid_instruction[20:16])
            decode_operand_b = memwb_register_data;
    end

    always @* begin
        load_use_stall = 1'b0;
        if (ifid_valid && idex_valid && idex_memory_read &&
            idex_rt != 5'd0) begin
            if ((decode_uses_rs && ifid_instruction[25:21] == idex_rt) ||
                (decode_uses_rt && ifid_instruction[20:16] == idex_rt))
                load_use_stall = 1'b1;
        end
    end

    always @* begin
        execute_operand_a = idex_operand_a;
        execute_operand_b_register = idex_operand_b;
        if (idex_alu_operation >= 4'd7 &&
            idex_alu_operation <= 4'd9)
            execute_operand_a =
                {27'b0, idex_instruction[10:6]};
        if (exmem_valid && exmem_register_write &&
            !exmem_memory_read && exmem_destination != 5'd0 &&
            exmem_destination == idex_rs)
            execute_operand_a = exmem_alu_result;
        else if (memwb_valid && memwb_register_write &&
                 memwb_destination != 5'd0 &&
                 memwb_destination == idex_rs)
            execute_operand_a = memwb_register_data;

        if (exmem_valid && exmem_register_write &&
            !exmem_memory_read && exmem_destination != 5'd0 &&
            exmem_destination == idex_rt)
            execute_operand_b_register = exmem_alu_result;
        else if (memwb_valid && memwb_register_write &&
                 memwb_destination != 5'd0 &&
                 memwb_destination == idex_rt)
            execute_operand_b_register = memwb_register_data;
    end

    assign execute_operand_b = idex_alu_uses_immediate
        ? idex_immediate : execute_operand_b_register;
    assign execute_destination =
        idex_link_register ? 5'd31 :
        (idex_destination_is_rd ? idex_rd : idex_rt);
    assign branch_target = idex_pc + 32'd4 + (idex_immediate << 2);
    assign jump_region = idex_pc[31:28] +
        ((idex_pc[27:0] >= 28'h0fffffc) ? 4'd1 : 4'd0);
    assign jump_target = idex_jump_register
        ? execute_operand_a
        : {jump_region, idex_instruction[25:0], 2'b00};
    assign jump_taken = idex_valid &&
        (idex_jump || idex_jump_register);
    assign branch_taken = idex_valid &&
        ((idex_branch_equal &&
          (execute_operand_a == execute_operand_b_register)) ||
         (idex_branch_not_equal &&
          (execute_operand_a != execute_operand_b_register)));
    assign execute_alignment_error =
        (idex_memory_read || idex_memory_write) &&
        (execute_result[1:0] != 2'b00);
    assign execute_exception = idex_valid &&
        (idex_illegal || (idex_check_overflow && execute_overflow) ||
         execute_alignment_error);

    always @* begin
        execute_exception_code = 3'd0;
        if (idex_illegal)
            execute_exception_code = 3'd2;
        else if (execute_alignment_error)
            execute_exception_code = 3'd3;
        else if (idex_check_overflow && execute_overflow)
            execute_exception_code = 3'd1;
    end

    mips32_alu alu (
        .operation_i(idex_alu_operation),
        .operand_a_i(execute_operand_a),
        .operand_b_i(execute_operand_b),
        .result_o(execute_result),
        .overflow_o(execute_overflow)
    );

    assign debug_load_stall_o = load_use_stall && !data_memory_stall;
    assign debug_branch_flush_o =
        (branch_taken || jump_taken) && !execute_exception &&
        !data_memory_stall;
    assign commit_valid_o = memwb_valid;
    assign commit_pc_o = memwb_pc;
    assign commit_instruction_o = memwb_instruction;
    assign commit_register_write_o =
        memwb_valid && memwb_register_write && memwb_destination != 5'd0;
    assign commit_register_o = memwb_destination;
    assign commit_register_data_o = memwb_register_data;
    assign commit_memory_write_o = memwb_valid && memwb_memory_write;
    assign commit_memory_address_o = memwb_memory_address;
    assign commit_memory_data_o = memwb_memory_data;

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            program_counter <= RESET_PC;
            ifid_valid <= 1'b0;
            ifid_pc <= 32'b0;
            ifid_instruction <= 32'b0;
            idex_valid <= 1'b0;
            idex_pc <= 32'b0;
            idex_instruction <= 32'b0;
            idex_rs <= 5'b0;
            idex_rt <= 5'b0;
            idex_rd <= 5'b0;
            idex_operand_a <= 32'b0;
            idex_operand_b <= 32'b0;
            idex_immediate <= 32'b0;
            idex_alu_operation <= ALU_ADD;
            idex_alu_uses_immediate <= 1'b0;
            idex_register_write <= 1'b0;
            idex_destination_is_rd <= 1'b0;
            idex_memory_read <= 1'b0;
            idex_memory_write <= 1'b0;
            idex_branch_equal <= 1'b0;
            idex_branch_not_equal <= 1'b0;
            idex_check_overflow <= 1'b0;
            idex_illegal <= 1'b0;
            idex_jump <= 1'b0;
            idex_jump_register <= 1'b0;
            idex_link_register <= 1'b0;
            exmem_valid <= 1'b0;
            exmem_pc <= 32'b0;
            exmem_instruction <= 32'b0;
            exmem_register_write <= 1'b0;
            exmem_destination <= 5'b0;
            exmem_memory_read <= 1'b0;
            exmem_memory_write <= 1'b0;
            exmem_alu_result <= 32'b0;
            exmem_store_data <= 32'b0;
            memwb_valid <= 1'b0;
            memwb_pc <= 32'b0;
            memwb_instruction <= 32'b0;
            memwb_register_write <= 1'b0;
            memwb_destination <= 5'b0;
            memwb_register_data <= 32'b0;
            memwb_memory_write <= 1'b0;
            memwb_memory_address <= 32'b0;
            memwb_memory_data <= 32'b0;
            halted_state <= 1'b0;
            exception_state <= 3'd0;
        end else if (halted_state) begin
            ifid_valid <= 1'b0;
            idex_valid <= 1'b0;
            exmem_valid <= 1'b0;
            memwb_valid <= 1'b0;
        end else if (data_memory_stall) begin
            memwb_valid <= 1'b0;
            if (idex_valid && memwb_valid && memwb_register_write &&
                memwb_destination != 5'd0) begin
                if (idex_rs == memwb_destination)
                    idex_operand_a <= memwb_register_data;
                if (idex_rt == memwb_destination)
                    idex_operand_b <= memwb_register_data;
            end
        end else begin
            if (data_memory_exception) begin
                memwb_valid <= 1'b0;
                exmem_valid <= 1'b0;
                idex_valid <= 1'b0;
                ifid_valid <= 1'b0;
                halted_state <= 1'b1;
                exception_state <= 3'd3;
            end else begin
                memwb_valid <= exmem_valid;
                memwb_pc <= exmem_pc;
                memwb_instruction <= exmem_instruction;
                memwb_register_write <= exmem_register_write;
                memwb_destination <= exmem_destination;
                memwb_register_data <= exmem_memory_read
                    ? dmem_read_data_i : exmem_alu_result;
                memwb_memory_write <= exmem_memory_write;
                memwb_memory_address <= exmem_alu_result;
                memwb_memory_data <= exmem_store_data;

                if (execute_exception) begin
                    exmem_valid <= 1'b0;
                    idex_valid <= 1'b0;
                    ifid_valid <= 1'b0;
                    halted_state <= 1'b1;
                    exception_state <= execute_exception_code;
                end else begin
                    exmem_valid <= idex_valid;
                    exmem_pc <= idex_pc;
                    exmem_instruction <= idex_instruction;
                    exmem_register_write <= idex_register_write;
                    exmem_destination <= execute_destination;
                    exmem_memory_read <= idex_memory_read;
                    exmem_memory_write <= idex_memory_write;
                    exmem_alu_result <= idex_link_register
                        ? idex_pc + 32'd8 : execute_result;
                    exmem_store_data <= execute_operand_b_register;

                    if (branch_taken || jump_taken) begin
                        program_counter <= branch_taken
                            ? branch_target : jump_target;
                        ifid_valid <= 1'b0;
                        idex_valid <= 1'b0;
                    end else if (load_use_stall) begin
                        idex_valid <= 1'b0;
                    end else begin
                        program_counter <= program_counter + 32'd4;
                        ifid_valid <= 1'b1;
                        ifid_pc <= program_counter;
                        ifid_instruction <= imem_instruction_i;

                        idex_valid <= ifid_valid;
                        idex_pc <= ifid_pc;
                        idex_instruction <= ifid_instruction;
                        idex_rs <= ifid_instruction[25:21];
                        idex_rt <= ifid_instruction[20:16];
                        idex_rd <= ifid_instruction[15:11];
                        idex_operand_a <= decode_operand_a;
                        idex_operand_b <= decode_operand_b;
                        idex_immediate <= decode_immediate_zero_extend
                            ? {16'b0, ifid_instruction[15:0]}
                            : {{16{ifid_instruction[15]}},
                               ifid_instruction[15:0]};
                        idex_alu_operation <= decode_alu_operation;
                        idex_alu_uses_immediate <=
                            decode_alu_uses_immediate;
                        idex_register_write <= decode_register_write;
                        idex_destination_is_rd <= decode_destination_is_rd;
                        idex_memory_read <= decode_memory_read;
                        idex_memory_write <= decode_memory_write;
                        idex_branch_equal <= decode_branch_equal;
                        idex_branch_not_equal <= decode_branch_not_equal;
                        idex_check_overflow <= decode_check_overflow;
                        idex_illegal <= decode_illegal;
                        idex_jump <= decode_jump;
                        idex_jump_register <= decode_jump_register;
                        idex_link_register <= decode_link_register;
                    end
                end
            end
        end
    end
endmodule

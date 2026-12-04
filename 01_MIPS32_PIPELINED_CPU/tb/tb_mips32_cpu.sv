`timescale 1ns/1ps

module tb_mips32_cpu;
    logic PCLK = 1'b0;
    logic PRESETn = 1'b0;
    logic [31:0] imem_address;
    logic [31:0] imem_instruction;
    logic dmem_valid;
    logic dmem_write;
    logic [31:0] dmem_address;
    logic [31:0] dmem_write_data;
    logic [31:0] dmem_read_data;
    logic dmem_ready;
    logic dmem_error;
    logic halted;
    logic [2:0] exception_code;
    logic commit_valid;
    logic [31:0] commit_pc;
    logic [31:0] commit_instruction;
    logic commit_register_write;
    logic [4:0] commit_register;
    logic [31:0] commit_register_data;
    logic commit_memory_write;
    logic [31:0] commit_memory_address;
    logic [31:0] commit_memory_data;
    logic debug_load_stall;
    logic debug_branch_flush;
    logic [31:0] instruction_memory [0:63];
    logic [31:0] data_memory [0:1023];
    integer load_stall_count = 0;
    integer branch_flush_count = 0;
    integer commit_count = 0;
    integer index;

    always #5 PCLK = !PCLK;

    assign imem_instruction = (imem_address[31:8] == 24'b0)
        ? instruction_memory[imem_address[7:2]] : 32'b0;
    assign dmem_read_data = (dmem_address[31:12] == 20'h00001)
        ? data_memory[dmem_address[11:2]] : 32'b0;

    assign dmem_ready = 1'b1;
    assign dmem_error = dmem_valid &&
        ((dmem_address[31:12] != 20'h00001) ||
         (dmem_address[1:0] != 2'b00));

    mips32_cpu dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .imem_address_o(imem_address),
        .imem_instruction_i(imem_instruction),
        .dmem_valid_o(dmem_valid),
        .dmem_write_o(dmem_write),
        .dmem_address_o(dmem_address),
        .dmem_write_data_o(dmem_write_data),
        .dmem_read_data_i(dmem_read_data),
        .dmem_ready_i(dmem_ready),
        .dmem_error_i(dmem_error),
        .halted_o(halted),
        .exception_code_o(exception_code),
        .commit_valid_o(commit_valid),
        .commit_pc_o(commit_pc),
        .commit_instruction_o(commit_instruction),
        .commit_register_write_o(commit_register_write),
        .commit_register_o(commit_register),
        .commit_register_data_o(commit_register_data),
        .commit_memory_write_o(commit_memory_write),
        .commit_memory_address_o(commit_memory_address),
        .commit_memory_data_o(commit_memory_data),
        .debug_load_stall_o(debug_load_stall),
        .debug_branch_flush_o(debug_branch_flush)
    );

    mips32_assertions cpu_assert_bind (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .commit_pc_o(commit_pc),
        .commit_valid_o(commit_valid),
        .commit_register_write_o(commit_register_write),
        .commit_register_o(commit_register),
        .commit_memory_write_o(commit_memory_write),
        .commit_memory_address_o(commit_memory_address[1:0])
    );

    always @(posedge PCLK) begin
        if (PRESETn && dmem_valid && dmem_ready && dmem_write &&
            !dmem_error)
            data_memory[dmem_address[11:2]] <= dmem_write_data;
    end

    always @(negedge PCLK) begin
        if (PRESETn) begin
            if (debug_load_stall)
                load_stall_count = load_stall_count + 1;
            if (debug_branch_flush)
                branch_flush_count = branch_flush_count + 1;
            if (commit_valid)
                commit_count = commit_count + 1;
        end
    end

    function automatic logic [31:0] encode_r(
        input logic [4:0] rs,
        input logic [4:0] rt,
        input logic [4:0] rd,
        input logic [5:0] funct
    );
        encode_r = {6'b0, rs, rt, rd, 5'b0, funct};
    endfunction

    function automatic logic [31:0] encode_i(
        input logic [5:0] opcode,
        input logic [4:0] rs,
        input logic [4:0] rt,
        input logic [15:0] immediate
    );
        encode_i = {opcode, rs, rt, immediate};
    endfunction

    task automatic clear_program;
        integer instruction_index;
        begin
            for (instruction_index = 0; instruction_index < 64;
                 instruction_index = instruction_index + 1)
                instruction_memory[instruction_index] = 32'b0;
        end
    endtask

    task automatic apply_reset;
        begin
            @(negedge PCLK);
            PRESETn = 1'b0;
            repeat (3) @(negedge PCLK);
            PRESETn = 1'b1;
            repeat (2) @(negedge PCLK);
        end
    endtask

    task automatic wait_for_halt(input logic [2:0] expected_exception);
        integer timeout_cycles;
        begin
            timeout_cycles = 0;
            while (!halted && timeout_cycles < 120) begin
                @(negedge PCLK);
                timeout_cycles = timeout_cycles + 1;
            end
            if (!halted)
                $fatal(1, "CPU did not halt for expected exception %0d",
                    expected_exception);
            repeat (2) @(negedge PCLK);
            if (exception_code !== expected_exception)
                $fatal(1, "Expected exception %0d, got %0d",
                    expected_exception, exception_code);
        end
    endtask

    task automatic check_register(
        input logic [4:0] address,
        input logic [31:0] expected
    );
        begin
            if (dut.register_file.registers[address] !== expected)
                $fatal(1, "Register %0d: expected %08x, got %08x",
                    address, expected, dut.register_file.registers[address]);
        end
    endtask

    initial begin
        $dumpfile("build/mips32_cpu.vcd");
        $dumpvars(0, tb_mips32_cpu);

        clear_program();
        for (index = 0; index < 1024; index = index + 1)
            data_memory[index] = 32'b0;

        instruction_memory[0] = encode_i(6'h08, 5'd0, 5'd1, 16'd10);
        instruction_memory[1] = encode_i(6'h08, 5'd0, 5'd2, 16'd3);
        instruction_memory[2] = encode_r(5'd1, 5'd2, 5'd3, 6'h20);
        instruction_memory[3] = encode_r(5'd3, 5'd2, 5'd4, 6'h22);
        instruction_memory[4] = encode_r(5'd3, 5'd1, 5'd5, 6'h24);
        instruction_memory[5] = encode_r(5'd3, 5'd2, 5'd6, 6'h25);
        instruction_memory[6] = encode_r(5'd3, 5'd2, 5'd7, 6'h26);
        instruction_memory[7] = encode_i(6'h0C, 5'd3, 5'd8, 16'd7);
        instruction_memory[8] = encode_i(6'h0D, 5'd8, 5'd9, 16'h0100);
        instruction_memory[9] = encode_i(6'h08, 5'd0, 5'd20, 16'h1000);
        instruction_memory[10] = encode_i(6'h2B, 5'd20, 5'd3, 16'd0);
        instruction_memory[11] = encode_i(6'h23, 5'd20, 5'd10, 16'd0);
        instruction_memory[12] = encode_r(5'd10, 5'd2, 5'd11, 6'h20);
        instruction_memory[13] = encode_r(5'd10, 5'd3, 5'd12, 6'h20);
        instruction_memory[14] = encode_i(6'h04, 5'd11, 5'd6, 16'd1);
        instruction_memory[15] = encode_i(6'h05, 5'd11, 5'd6, 16'd1);
        instruction_memory[16] = encode_i(6'h08, 5'd0, 5'd15, 16'd999);
        instruction_memory[17] = encode_i(6'h08, 5'd0, 5'd13, 16'd77);
        instruction_memory[18] = encode_i(6'h04, 5'd13, 5'd13, 16'd1);
        instruction_memory[19] = encode_i(6'h08, 5'd0, 5'd14, 16'd999);
        instruction_memory[20] = encode_i(6'h08, 5'd0, 5'd14, 16'd88);
        instruction_memory[21] = encode_i(6'h04, 5'd0, 5'd0, 16'hFFFF);

        apply_reset();
        repeat (180) @(negedge PCLK);

        check_register(5'd0, 32'd0);
        check_register(5'd1, 32'd10);
        check_register(5'd2, 32'd3);
        check_register(5'd3, 32'd13);
        check_register(5'd4, 32'd10);
        check_register(5'd5, 32'd8);
        check_register(5'd6, 32'd15);
        check_register(5'd7, 32'd14);
        check_register(5'd8, 32'd5);
        check_register(5'd9, 32'h0000_0105);
        check_register(5'd10, 32'd13);
        check_register(5'd11, 32'd16);
        check_register(5'd12, 32'd26);
        check_register(5'd13, 32'd77);
        check_register(5'd14, 32'd88);
        if (data_memory[0] !== 32'd13)
            $fatal(1, "Store/load memory result is incorrect");
        if (load_stall_count == 0)
            $fatal(1, "Load-use dependency did not stall the pipeline");
        if (branch_flush_count < 2)
            $fatal(1, "Taken branches did not flush younger instructions");
        check_register(5'd15, 32'd0);
        if (commit_count < 20)
            $fatal(1, "Too few instructions retired: %0d", commit_count);

        clear_program();
        instruction_memory[0] = encode_i(6'h08, 5'd0, 5'd2, 16'd9);
        instruction_memory[1] = encode_i(6'h08, 5'd0, 5'd1, 16'd1);
        for (index = 0; index < 30; index = index + 1)
            instruction_memory[index + 2] =
                encode_r(5'd1, 5'd1, 5'd1, 6'h20);
        instruction_memory[32] = encode_r(5'd1, 5'd1, 5'd2, 6'h20);
        instruction_memory[33] = 32'b0;
        apply_reset();
        wait_for_halt(3'd1);
        check_register(5'd2, 32'd9);

        clear_program();
        instruction_memory[0] = 32'hFC00_0000;
        apply_reset();
        wait_for_halt(3'd2);

        clear_program();
        instruction_memory[0] = encode_i(6'h23, 5'd0, 5'd1, 16'd1);
        apply_reset();
        wait_for_halt(3'd3);

        $display("PASS: CPU ALU, forwarding, load-use stall, branch flush, memory and exception tests");
        $finish;
    end

    initial begin
        #200000;
        $fatal(1, "CPU testbench watchdog expired");
    end
endmodule

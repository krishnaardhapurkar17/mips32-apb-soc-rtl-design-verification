`timescale 1ns/1ps

module tb_integrated_soc;
    logic PCLK = 1'b0;
    logic PRESETn = 1'b0;
    logic [31:0] gpio_input_i = 32'b0;
    logic [31:0] gpio_output_o;
    logic [31:0] gpio_direction_o;
    logic uart_tx_o;
    logic uart_busy_o;
    logic irq_o;
    logic halted_o;
    logic [2:0] exception_code_o;
    logic commit_valid_o;
    logic [31:0] commit_pc_o;
    logic [31:0] commit_instruction_o;
    logic commit_register_write_o;
    logic [4:0] commit_register_o;
    logic [31:0] commit_register_data_o;
    logic commit_memory_write_o;
    logic [31:0] commit_memory_address_o;
    logic [31:0] commit_memory_data_o;
    logic debug_load_stall_o;
    logic debug_branch_flush_o;
    logic gpio_read_seen = 1'b0;
    logic timer_status_read_seen = 1'b0;
    integer cycle_count = 0;
    integer committed_instructions = 0;
    integer committed_stores = 0;
    integer bit_index;

    always #5 PCLK = ~PCLK;

    always @(posedge PCLK) begin
        cycle_count <= cycle_count + 1;
        if (commit_valid_o)
            committed_instructions <= committed_instructions + 1;
        if (commit_memory_write_o)
            committed_stores <= committed_stores + 1;
        if (commit_valid_o && commit_register_write_o &&
            commit_register_o == 5'd9 && commit_register_data_o == 32'd42)
            gpio_read_seen <= 1'b1;
        if (commit_valid_o && commit_register_write_o &&
            commit_register_o == 5'd10 && commit_register_data_o == 32'd1)
            timer_status_read_seen <= 1'b1;
    end

    integrated_soc #(
        .APB_WAIT_CYCLES(2),
        .UART_BAUD_DIVISOR(4),
        .PROGRAM_FILE("program.hex")
    ) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .gpio_input_i(gpio_input_i),
        .gpio_output_o(gpio_output_o),
        .gpio_direction_o(gpio_direction_o),
        .uart_tx_o(uart_tx_o),
        .uart_busy_o(uart_busy_o),
        .irq_o(irq_o),
        .halted_o(halted_o),
        .exception_code_o(exception_code_o),
        .commit_valid_o(commit_valid_o),
        .commit_pc_o(commit_pc_o),
        .commit_instruction_o(commit_instruction_o),
        .commit_register_write_o(commit_register_write_o),
        .commit_register_o(commit_register_o),
        .commit_register_data_o(commit_register_data_o),
        .commit_memory_write_o(commit_memory_write_o),
        .commit_memory_address_o(commit_memory_address_o),
        .commit_memory_data_o(commit_memory_data_o),
        .debug_load_stall_o(debug_load_stall_o),
        .debug_branch_flush_o(debug_branch_flush_o)
    );

    initial begin
        $dumpfile("build/integrated_soc.vcd");
        $dumpvars(0, tb_integrated_soc);
        repeat (4) @(posedge PCLK);
        @(negedge PCLK);
        PRESETn = 1'b1;

        wait (uart_tx_o == 1'b0);
        repeat (6) @(posedge PCLK);
        #1;
        for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
            if (uart_tx_o !== ((8'hA6 >> bit_index) & 1'b1))
                $fatal(1, "UART data bit %0d mismatch", bit_index);
            repeat (4) @(posedge PCLK);
            #1;
        end
        if (uart_tx_o !== 1'b1)
            $fatal(1, "UART stop bit mismatch");
        repeat (4) @(posedge PCLK);

        wait (gpio_output_o == 32'd42 && irq_o && !uart_busy_o);
        if (gpio_direction_o !== 32'hFFFF_FFFF)
            $fatal(1, "GPIO direction mismatch: %08x", gpio_direction_o);
        if (dut.data_memory[0] !== 32'd42)
            $fatal(1, "RAM round-trip mismatch: %08x", dut.data_memory[0]);
        if (halted_o || exception_code_o != 0)
            $fatal(1, "CPU halted unexpectedly with exception %0d", exception_code_o);
        if (committed_stores != 8)
            $fatal(1, "Expected 8 completed stores, observed %0d", committed_stores);
        if (committed_instructions < 18)
            $fatal(1, "Too few instructions committed: %0d", committed_instructions);
        if (!gpio_read_seen)
            $fatal(1, "CPU did not read back the GPIO output register");
        if (!timer_status_read_seen)
            $fatal(1, "CPU did not read the timer expiry status");

        $display(
            "PASS integrated SoC: cycles=%0d commits=%0d stores=%0d GPIO=%0d timer_irq=%0b",
            cycle_count, committed_instructions, committed_stores,
            gpio_output_o, irq_o
        );
        $finish;
    end

    initial begin
        repeat (4000) @(posedge PCLK);
        $fatal(1, "Integrated SoC timeout");
    end
endmodule

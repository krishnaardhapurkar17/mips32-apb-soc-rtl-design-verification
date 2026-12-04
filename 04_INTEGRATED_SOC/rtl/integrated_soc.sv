`timescale 1ns/1ps

module integrated_soc #(
    parameter integer APB_WAIT_CYCLES = 2,
    parameter logic [31:0] UART_BAUD_DIVISOR = 32'd4,
    parameter PROGRAM_FILE = "program.hex"
) (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] gpio_input_i,
    output logic [31:0] gpio_output_o,
    output logic [31:0] gpio_direction_o,
    output logic        uart_tx_o,
    output logic        uart_busy_o,
    output logic        irq_o,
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
    logic [31:0] instruction_memory [0:255];
    logic [31:0] data_memory [0:1023];
    logic [31:0] imem_address;
    logic [31:0] imem_instruction;
    logic dmem_valid;
    logic dmem_write;
    logic [31:0] dmem_address;
    logic [31:0] dmem_write_data;
    logic [31:0] dmem_read_data;
    logic dmem_ready;
    logic dmem_error;
    logic apb_address;
    logic ram_address;
    logic bridge_ready;
    logic [31:0] bridge_read_data;
    logic bridge_error;
    logic PSEL;
    logic PENABLE;
    logic PWRITE;
    logic [31:0] PADDR;
    logic [31:0] PWDATA;
    logic [31:0] PRDATA;
    logic PREADY;
    logic PSLVERR;
    integer index;
    localparam integer PROGRAM_WORDS = 20;

    initial begin
        for (index = 0; index < 256; index = index + 1)
            instruction_memory[index] = 32'b0;
        for (index = 0; index < 1024; index = index + 1)
            data_memory[index] = 32'b0;
        $readmemh(PROGRAM_FILE, instruction_memory, 0, PROGRAM_WORDS - 1);
    end

    always @* begin
        imem_instruction = 32'b0;
        if ((imem_address[31:10] == 0) && (imem_address[1:0] == 0))
            imem_instruction = instruction_memory[imem_address[9:2]];
    end

    assign apb_address = (dmem_address <= 32'h0000_02FF);
    assign ram_address = (dmem_address >= 32'h0000_1000) &&
                         (dmem_address <= 32'h0000_1FFF);

    always @* begin
        dmem_ready = 1'b0;
        dmem_read_data = 32'b0;
        dmem_error = 1'b0;
        if (dmem_valid) begin
            if (apb_address) begin
                dmem_ready = bridge_ready;
                dmem_read_data = bridge_read_data;
                dmem_error = bridge_error;
            end else if (ram_address) begin
                dmem_ready = 1'b1;
                dmem_read_data = data_memory[dmem_address[11:2]];
            end else begin
                dmem_ready = 1'b1;
                dmem_error = 1'b1;
            end
        end
    end

    always_ff @(posedge PCLK) begin
        if (dmem_valid && dmem_ready && ram_address && dmem_write)
            data_memory[dmem_address[11:2]] <= dmem_write_data;
    end

    mips32_cpu cpu (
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

    cpu_apb_bridge bridge (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .request_valid_i(dmem_valid && apb_address),
        .request_write_i(dmem_write),
        .request_address_i(dmem_address),
        .request_write_data_i(dmem_write_data),
        .request_ready_o(bridge_ready),
        .request_read_data_o(bridge_read_data),
        .request_error_o(bridge_error),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    apb_soc #(
        .APB_WAIT_CYCLES(APB_WAIT_CYCLES),
        .UART_DEFAULT_BAUD_DIVISOR(UART_BAUD_DIVISOR)
    ) peripherals (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .gpio_input_i(gpio_input_i),
        .gpio_output_o(gpio_output_o),
        .gpio_direction_o(gpio_direction_o),
        .uart_tx_o(uart_tx_o),
        .uart_busy_o(uart_busy_o),
        .irq_o(irq_o)
    );
endmodule

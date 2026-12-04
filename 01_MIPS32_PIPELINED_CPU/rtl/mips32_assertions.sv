`timescale 1ns/1ps

module mips32_assertions (
    input logic        PCLK,
    input logic        PRESETn,
    input logic [31:0] commit_pc_o,
    input logic        commit_valid_o,
    input logic        commit_register_write_o,
    input logic [4:0]  commit_register_o,
    input logic        commit_memory_write_o,
    input logic [1:0]  commit_memory_address_o
);
    always @(posedge PCLK) begin
        if (PRESETn) begin
            if (commit_register_write_o &&
                commit_register_o == 5'd0)
                $error("CPU attempted to retire a write to r0");

            if (commit_valid_o &&
                commit_pc_o === 32'hxxxx_xxxx)
                $error("CPU retired an unknown PC");

            if (commit_memory_write_o &&
                commit_memory_address_o != 2'b00)
                $error("CPU memory write is unaligned");
        end
    end
endmodule

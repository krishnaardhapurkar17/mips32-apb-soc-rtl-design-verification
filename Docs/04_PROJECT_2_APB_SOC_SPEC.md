# Project 2 — AMBA APB Peripheral Subsystem

## 1. Objective

Design a memory-mapped peripheral subsystem using an APB-style interface, including address decoding and selected peripherals. The project demonstrates bus protocol understanding, register-map design, modular RTL and subsystem integration.

**Compliance constraint:** State the exact APB profile implemented. Do not claim complete AMBA APB compliance if optional features or required protocol behavior are omitted.

## 2. Proposed architecture

- APB master/BFM
- Address decoder
- Slave select routing/interconnect
- GPIO peripheral
- UART transmitter
- Timer/counter
- Interrupt aggregation/output
- Top-level subsystem

For the three-day sprint, a UART transmitter-only implementation is acceptable if receive functionality is explicitly listed as out of scope.

## 3. APB signal definition

Common APB signals:
- `PCLK`
- `PRESETn`
- `PADDR`
- `PSELx`
- `PENABLE`
- `PWRITE`
- `PWDATA`
- `PRDATA`
- `PREADY`
- `PSLVERR` (if implemented)

For a basic transfer:
1. Setup: selected slave, `PENABLE=0`.
2. Access: selected slave, `PENABLE=1`.
3. Completion: access phase and `PREADY=1`.

During wait states, control/address/write data must remain stable as required by the selected APB specification.

### Frozen implementation profile

The initial implementation uses a 32-bit, APB3-style single-master interface with `PREADY` and `PSLVERR`. Transfers use the setup/access sequence described above; peripheral side effects occur only on a completed access.

The design does not implement APB4 `PSTRB` or `PPROT`, multiple masters, protection attributes, or a full AMBA compliance suite. It is an APB-based subsystem, not a claim of full AMBA APB compliance.

- `PCLK`: one synchronous clock for the subsystem.
- `PRESETn`: active-low asynchronous assertion; all documented registers reset to their stated values.
- Address and data widths: 32 bits; word registers require aligned accesses.
- Unaligned accesses return `PSLVERR` and do not update a peripheral.
- GPIO, timer and UART peripheral accesses complete with zero peripheral wait states.
- `apb_soc` exposes `APB_WAIT_CYCLES` for exercising interconnect wait-state handling; its default is zero.
- `PSLVERR` is asserted on a completed unmapped access, unsupported register access, or rejected UART write. Unmapped reads return zero.
- Timer expiry drives the subsystem's single interrupt output.

## 4. Frozen address map

All addresses below are byte addresses. A peripheral is selected only when the full address lies in its 256-byte window; all other addresses are unmapped. Register offsets are word-aligned.

| Address range | Block | Purpose |
|---|---|---|
| `0x0000_0000–0x0000_00FF` | GPIO | Data, direction and synchronized input |
| `0x0000_0100–0x0000_01FF` | UART | TX data, status, control and baud divisor |
| `0x0000_0200–0x0000_02FF` | Timer | Count, compare, control and status |
| Other | Unmapped | `PREADY=1`, `PSLVERR=1` on access; reads return zero |

Address decode uses the full `PADDR[31:8]` window. Only one slave can be selected for a mapped transfer.

## 5. Example register map

### GPIO

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x00` | DATA | R/W | GPIO output/input value |
| `0x04` | DIR | R/W | Direction control |
| `0x08` | INPUT | R | Synchronized input sample, if implemented |

Implemented GPIO width is 32 bits. DATA and DIR reset to zero. INPUT is sampled through a two-register synchronizer and is read-only; writes to INPUT return an error. Readback of DATA returns the output data register.

### UART TX

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x00` | TXDATA | W | Transmit byte |
| `0x04` | STATUS | R | Busy/ready status |
| `0x08` | CTRL | R/W | Enable/configuration |
| `0x0C` | BAUDDIV | R/W | PCLK cycles per serial bit |

The UART uses a 50 MHz default clock assumption, divisor 434 by default (approximately 115.2 kbaud), 8-N-1 framing, LSB-first data, and an idle-high TX output. BAUDDIV is writable; zero is treated as one clock per bit. CTRL bit 0 enables transmission and resets low. STATUS bit 0 is busy and bit 1 is ready. TXDATA writes while disabled or busy return `PSLVERR`; there is no FIFO. The divisor cannot be changed while transmitting. RX is out of scope.

### Timer

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x00` | COUNT | R | Current count |
| `0x04` | COMPARE | R/W | Expiry threshold |
| `0x08` | CTRL | R/W | Enable/periodic/clear |
| `0x0C` | STATUS | R/W or W1C | Expiry flag |

The timer is a 32-bit up-counter. COMPARE resets to zero. CTRL bit 0 enables counting, bit 1 selects periodic mode, and bit 2 clears COUNT when written as one (self-clearing). At an enabled clock edge where COUNT equals COMPARE, STATUS bit 0 is set and IRQ asserts. One-shot mode clears CTRL enable; periodic mode reloads COUNT to zero and remains enabled. STATUS is write-one-to-clear. Control and status reset to zero.

## 6. Peripheral requirements

### GPIO
- Output register.
- Direction register.
- Input sampling if included.
- Defined reset values.
- Read/write behavior.

### UART transmitter
- Idle-high TX line.
- Start bit, data bits, optional parity, stop bit as specified.
- Busy/ready status.
- No new data accepted while busy unless a FIFO is implemented.
- Baud timing derived from documented clock/divisor.

### Timer
- Enable control.
- Counter increment.
- Compare/expiry event.
- Status flag.
- Interrupt output.
- Defined clear/reload behavior.

## 7. Verification plan

| Test ID | Scenario | Expected result |
|---|---|---|
| APB-001 | Setup phase | Correct select/control |
| APB-002 | Access phase | Correct access sequencing |
| APB-003 | Write transfer | Selected register updates |
| APB-004 | Read transfer | Correct read data |
| APB-005 | Back-to-back transfer | No stale selection/data |
| APB-006 | Wait state | Master holds controls stable |
| APB-007 | Unmapped address | Defined default/error behavior |
| GPIO-001 | DATA write/read | Value retained/read correctly |
| GPIO-002 | DIR write/read | Direction state correct |
| UART-001 | TX frame | Start/data/stop sequence correct |
| UART-002 | Busy handling | Busy/ready behavior correct |
| TIMER-001 | Compare expiry | Status/interrupt asserted |
| TIMER-002 | Clear/reload | Correct deassert/restart behavior |
| SOC-RESET-001 | Reset | Registers and outputs reset as specified |

## 8. Required evidence

- APB state/transaction diagram
- Address map and register map
- RTL source and module hierarchy
- Protocol assertion/test results
- GPIO, UART and timer tests
- Waveforms for setup/access/wait/complete
- Synthesis log/statistics
- Known limitations and unsupported features

## 9. Completion criteria

- APB transactions behave according to the documented profile.
- Address decode selects exactly the intended peripheral.
- All implemented peripherals pass their directed tests.
- Reset and unmapped-address behavior are tested.
- Synthesis completes.
- Evidence and limitations are recorded.

## 10. Implementation status

Status is updated as implementation and reproducible evidence become available.

| Deliverable | Status | Evidence |
|---|---|---|
| Profile, address map and register semantics | Complete | Frozen in this specification |
| RTL modules and subsystem integration | Complete | `02_AMBA_APB_SOC/rtl/` |
| Directed APB/peripheral tests | Complete | 31 transactions pass at both zero and two wait cycles; `build/apb_sim.log` |
| Lint and synthesis | Complete | Verilator lint clean; Yosys generic synthesis: 189 cells |

Known scope limits: no UART receiver, FIFO, APB4 byte strobes/protection signals, or multiple masters. The standalone APB subsystem has no CPU master; the separate `04_INTEGRATED_SOC` project contains the tested CPU/APB bridge. The wait-state parameter is for protocol exercise; the implemented peripherals themselves are zero-wait.

from dataclasses import dataclass


@dataclass
class ApbReferenceModel:
    gpio_data: int = 0
    gpio_direction: int = 0
    uart_enabled: bool = False
    uart_divisor: int = 434
    uart_busy_cycles: int = 0
    timer_compare: int = 0
    timer_count: int = 0
    timer_enabled: bool = False
    timer_periodic: bool = False
    timer_expired: bool = False

    def can_write(self, address: int, value: int = 0) -> bool:
        if address in (0x0000_0000, 0x0000_0004):
            return True
        if address == 0x0000_0100:
            return self.uart_enabled and not self.uart_busy_cycles
        if address == 0x0000_0108:
            return True
        if address == 0x0000_010C:
            return not self.uart_busy_cycles
        if address in (0x0000_0204, 0x0000_0208, 0x0000_020C):
            return True
        return False

    def write(self, address: int, value: int) -> bool:
        value &= 0xFFFF_FFFF
        if not self.can_write(address, value):
            return False
        if address == 0x0000_0000:
            self.gpio_data = value
        elif address == 0x0000_0004:
            self.gpio_direction = value
        elif address == 0x0000_0100:
            self.uart_busy_cycles = 10 * max(self.uart_divisor, 1)
        elif address == 0x0000_0108:
            self.uart_enabled = bool(value & 1)
        elif address == 0x0000_010C:
            self.uart_divisor = value
        elif address == 0x0000_0204:
            self.timer_compare = value
        elif address == 0x0000_0208:
            self.timer_enabled = bool(value & 1)
            self.timer_periodic = bool(value & 2)
            if value & 4:
                self.timer_count = 0
        elif address == 0x0000_020C:
            if value & 1:
                self.timer_expired = False
        else:
            return False
        return True

    def tick(self) -> None:
        if self.uart_busy_cycles:
            self.uart_busy_cycles -= 1
        if not self.timer_enabled:
            return
        if self.timer_count == self.timer_compare:
            self.timer_expired = True
            if self.timer_periodic:
                self.timer_count = 0
            else:
                self.timer_enabled = False
        else:
            self.timer_count = (self.timer_count + 1) & 0xFFFF_FFFF

    def read(self, address: int, gpio_input: int = 0) -> tuple[bool, int]:
        registers = {
            0x0000_0000: self.gpio_data,
            0x0000_0004: self.gpio_direction,
            0x0000_0008: gpio_input,
            0x0000_0104: int(bool(self.uart_busy_cycles)) | (
                int(self.uart_enabled and not self.uart_busy_cycles) << 1
            ),
            0x0000_0108: int(self.uart_enabled),
            0x0000_010C: self.uart_divisor,
            0x0000_0200: self.timer_count,
            0x0000_0204: self.timer_compare,
            0x0000_0208: (int(self.timer_periodic) << 1)
            | int(self.timer_enabled),
            0x0000_020C: int(self.timer_expired),
        }
        return (address in registers, registers.get(address, 0))

# Nexys A7 · Matrix keypad to PC over UART

`FPGA` · `VERILOG` · `UART` · `KEYPAD`

Six-by-six keypad scanning with seven-segment display and UART output.

## How it works

One column is driven low at a time. The scanner encodes row times six plus column. At 100 MHz the inclusive counter gives 1,000,001 clocks per column and about 60 ms per sweep. The display logic starts TX on a key_valid rising edge when idle.

**Matrix rows → Scanner → Display and UART**

[Start with the source](keypad_scanner.v) · [Related implementation](keypad_display.v)

## Reproduction notes

Add the four Verilog sources to Vivado with keypad_display as top. Supply board constraints for clock, rows, columns, display, reset and TX before implementation. Check the serial port in uart_to_notepad.py before using it.

## Suggested validation

Hold one key across three sweeps, bounce its release and press a second key while TX is busy. Count UART frames and define a busy policy.

## Review note

External rows feed the scanner directly. Synchronize each input, qualify a stable key over complete sweeps and require release before rearming to prevent repeated held-key events.

---

[Gagandeep L S](https://github.com/Gagandeep-25) · [Project files](https://github.com/Gagandeep-25/Keyboard_UART)

[License](LICENSE)

---

<details>
<summary>Original project notes and supporting material</summary>

This project features a complete hardware-to-software pipeline that interfaces a **6x6 Matrix Keypad** with a **Nexys A7 FPGA**. The system uses a custom-designed **transparent PCB** to house the keypad, which then communicates with a PC to simulate real-time keyboard input into applications like **Microsoft Word**, **Notepad**, and **Tera Term**.

## 🛠️ Implementation Overview

### 1. Hardware: Nexys A7 & Custom PCB
The project is centered around the **Xilinx Nexys A7 (Artix-7)** FPGA. 
* **Custom Transparent PCB**: The 6x6 matrix keypad is mounted on a custom-etched transparent PCB, providing a unique aesthetic and stable electrical interface.
* **FPGA Logic (Verilog)**:
    * **Scan Engine**: A high-frequency scanner that cycles through columns at a 10ms rate to ensure zero missed keystrokes.
    * **Edge Detection**: Implements "One-Press, One-Character" logic using rising-edge detection on the `key_valid` signal, preventing unintended character repeating.
    * **7-Segment Feedback**: The Nexys A7's onboard 7-segment display provides immediate visual confirmation of the key pressed.
    * **UART Core**: A custom-built UART transmitter handles serial encapsulation.

### 2. Software: Python & Serial Monitoring
The system provides two ways to view and interact with the data:
* **HID Simulation (Python)**: Using `pyserial` and `pyautogui`, the system acts as a "Software HID." It listens to the FPGA's COM port and injects the characters directly into **Microsoft Word** or **Notepad** as if a standard keyboard were plugged in.
* **Terminal Debugging (Tera Term 5)**: For low-level data verification, the system is fully compatible with **Tera Term 5**, allowing you to monitor raw ASCII transmission and baud rate stability.

---

## 📌 Technical Specifications

| Feature | Details |
| :--- | :--- |
| **FPGA Board** | Nexys A7 (XC7A100T-1CSG324C) |
| **Matrix Size** | 6 Rows x 6 Columns (36 Keys) |
| **Interface** | UART (8-N-1) |
| **Baud Rate** | 9600 (Current Verilog Config) / 115200 (Python Config) |
| **Scanning Rate** | 100Hz (10ms interval) |
| **Visual Output** | Nexys A7 Onboard 7-Segment Display |
| **Software Compatibility** | Windows (Notepad, Word), Tera Term 5, Python 3.x |

---

## 🔌 Pin Mapping (Nexys A7)

| Port Name | Nexys A7 Pin (Typical) | Function |
| :--- | :--- | :--- |
| `clk` | E3 | 100MHz System Clock |
| `rst` | C12 | CPU Reset (Active Low) |
| `rows[5:0]` | Pmod Header / GPIO | Keypad Row Inputs |
| `cols[5:0]` | Pmod Header / GPIO | Keypad Column Outputs |
| `uart_tx` | D10 | FPGA TX -> USB-UART Bridge |
| `seg[6:0]` | L18 to L13 | 7-Segment Cathodes |
| `an[7:0]` | J17 to U13 | 7-Segment Anodes |

---

## 🚀 Setup & Usage

### 1. Verilog Deployment
1. Load the provided `.v` files into **Vivado**.
2. Create an XDC file matching the Nexys A7 pinout.
3. Generate Bitstream and program the Nexys A7 via the micro-USB PROG port.

### 2. Python HID Bridge
1. Install requirements: `pip install pyserial pyautogui`.
2. Locate your Nexys A7 COM Port via Device Manager.
3. Run `python bridge.py`.
4. **Note:** Ensure **Tera Term** is closed before running the Python script, as only one application can control the COM port at a time.

### 3. Tera Term 5 Monitoring
1. Open **Tera Term 5**.
2. Select the Serial Port for the Nexys A7.
3. Set the Baud Rate (ensure it matches your Verilog code, default 9600).
4. Press keys on the transparent PCB to see the ASCII characters appear in the terminal.

---

## 🔍 Key Logic Detail: ASCII Mapping
The Verilog top module automatically converts the matrix coordinates into ASCII hex codes:
- **Keys 0-25**: Mapped to ASCII `0x41` - `0x5A` (**A-Z**)
- **Keys 26-35**: Mapped to ASCII `0x30` - `0x39` (**0-9**)
- **Default**: Mapped to `?` for undefined key states.

</details>

import serial
import time
import os
from datetime import datetime
from docx import Document


PORT = "COM4"
BAUD = 115200
WORD_FILE = "uart_output.docx"
SAVE_INTERVAL = 0.5   # seconds
RECONNECT_DELAY = 2



def timestamp():
    return datetime.now().strftime("[%H:%M:%S.%f] ")[:-3]


def open_word(path):
    os.startfile(os.path.abspath(path))   # Windows-safe


def open_serial():
    while True:
        try:
            ser = serial.Serial(
                port=PORT,
                baudrate=BAUD,
                bytesize=serial.EIGHTBITS,
                parity=serial.PARITY_NONE,
                stopbits=serial.STOPBITS_ONE,
                timeout=0.1
            )
            ser.reset_input_buffer()
            print(f"Connected to {PORT} @ {BAUD}")
            return ser
        except serial.SerialException as e:
            print(f"UART not ready ({e}), retrying...")
            time.sleep(RECONNECT_DELAY)


def main():
    print(f"Opening UART on {PORT} @ {BAUD}")

    # ---------- AUTO CREATE WORD FILE ----------
    if not os.path.exists(WORD_FILE):
        doc = Document()
        doc.add_heading("UART OUTPUT LOG", level=1)
        doc.add_paragraph("Logging started...\n")
        doc.save(WORD_FILE)
        print("Word file created")
    else:
        doc = Document(WORD_FILE)
        print("Word file loaded")

    open_word(WORD_FILE)
    print("MS Word opened")
    print("Listening to UART... Ctrl+C to stop\n")

    ser = open_serial()

    paragraph = doc.add_paragraph()
    last_save = time.time()

    try:
        while True:
            try:
                data = ser.read(64)
                if data:
                    text = data.decode("ascii", errors="replace")
                    line = timestamp() + text

                    print(line, end="")

                
                    paragraph.add_run(line)

                # Auto-save Word
                if time.time() - last_save > SAVE_INTERVAL:
                    doc.save(WORD_FILE)
                    last_save = time.time()

            except serial.SerialException:
                print("\nUART disconnected. Reconnecting...")
                ser.close()
                ser = open_serial()

    except KeyboardInterrupt:
        print("\nStopping...")

    finally:
        try:
            ser.close()
        except Exception:
            pass
        doc.save(WORD_FILE)
        print("UART closed, Word file saved")


if __name__ == "__main__":
    main()

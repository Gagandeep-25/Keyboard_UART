import serial
import time
import pyautogui

PORT = "COM4"        
BAUD = 115200
START_DELAY = 5   

def main():
    print(f"Opening UART on {PORT} @ {BAUD}")

    ser = serial.Serial(
        port=PORT,
        baudrate=BAUD,
        bytesize=serial.EIGHTBITS,
        parity=serial.PARITY_NONE,
        stopbits=serial.STOPBITS_ONE,
        timeout=0.1
    )

    print("UART opened successfully.")
    print(f"You have {START_DELAY} seconds to click inside the Word document...")
    time.sleep(START_DELAY)

    print("Typing UART data into Word (Ctrl+C to stop)")

    try:
        while True:
            data = ser.read(1)

            if not data:
                continue

            try:
                ch = data.decode("ascii")
            except UnicodeDecodeError:
                continue

        
            if ch.isprintable():
                pyautogui.typewrite(ch)
            elif ch == "\n":
                pyautogui.press("enter")

    except KeyboardInterrupt:
        print("\nStopping...")

    finally:
        ser.close()
        print("UART closed")


if __name__ == "__main__":
    main()

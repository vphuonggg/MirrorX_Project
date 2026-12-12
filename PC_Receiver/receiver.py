import socket
import subprocess
import sys
import shutil

PORT = 5000

def get_local_ip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 80))
        return s.getsockname()[0]
    except Exception:
        return "127.0.0.1"
    finally:
        s.close()

def main():
    ffplay_path = shutil.which("ffplay") or "ffplay.exe"
    local_ip = get_local_ip()
    print("==============================================")
    print(f" MirrorX PC Receiver dang lang nghe tai:")
    print(f" IP   : {local_ip}")
    print(f" Port : {PORT}")
    print("==============================================")
    print("Hay nhap IP tren vao app MirrorX tren iPhone va bam Ghi man hinh.")

    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(("0.0.0.0", PORT))
    server.listen(1)

    while True:
        print("\nDang cho ket noi tu iPhone...")
        conn, addr = server.accept()
        print(f"Da ket noi tu {addr[0]}:{addr[1]}")

        cmd = [
            ffplay_path,
            "-f", "h264",
            "-fflags", "nobuffer",
            "-flags", "low_delay",
            "-framedrop",
            "-probesize", "32",
            "-analyzeduration", "0",
            "-sync", "ext",
            "-window_title", "MirrorX - Low Latency Stream",
            "-i", "-"
        ]

        try:
            proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
        except FileNotFoundError:
            print("LOI: Khong tim thay ffplay! Hay tai FFmpeg va dat ffplay.exe cung thu muc nay.")
            conn.close()
            sys.exit(1)

        try:
            while True:
                chunk = conn.recv(65536)
                if not chunk:
                    break
                if proc.poll() is not None:
                    break
                proc.stdin.write(chunk)
                proc.stdin.flush()
        except Exception as e:
            print(f"Ngat ket noi: {e}")
        finally:
            conn.close()
            if proc.stdin:
                try:
                    proc.stdin.close()
                except Exception:
                    pass
            proc.terminate()
            print("Da dong phien chieu.")

if __name__ == "__main__":
    main()

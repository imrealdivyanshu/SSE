# Binary Exploitation Lab - Command Reference

## Table of Contents
1. [Docker Installation & Setup](#docker-installation--setup)
2. [Running the Lab Environment](#running-the-lab-environment)
3. [GDB with GEF Commands](#gdb-with-gef-commands)
4. [Compilation Flags Explained](#compilation-flags-explained)
5. [Working with Docker Containers](#working-with-docker-containers)
6. [Creating and Running Exploits](#creating-and-running-exploits)

---

## Docker Installation & Setup

### Docker Installation (Ubuntu)
This guide assumes:
- Ubuntu 20.04 / 22.04 / 24.04
- You are using a regular (non-root) user with sudo

#### Install Required Dependencies
```bash
sudo apt update
sudo apt install -y \
  ca-certificates \
  curl \
  gnupg \
  lsb-release
```

#### Add Docker's Official GPG Key
```bash
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
```

#### Add Docker Repository
```bash
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

#### Install Docker Engine
```bash
sudo apt update
sudo apt install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin
```

#### Start & Enable Docker
```bash
sudo systemctl enable --now docker

# Check status:
systemctl status docker
```

You should see:
```
Active: active (running)
```

#### Test Docker (Root Test)
```bash
sudo docker run hello-world
```

**SUCCESS OUTPUT SHOULD INCLUDE:**
```
Hello from Docker!
This message shows that your installation appears to be working correctly.
```

#### Add Your User to Docker Group
```bash
sudo usermod -aG docker $USER
newgrp docker

# Test without sudo:
sudo docker run hello-world
```

---

## Running the Lab Environment

### Linux/Mac Users
```bash
chmod +x start.sh
./start.sh
```

### Windows Users
```cmd
start.bat
```

### What Happens:
1. Builds a Docker image with all required tools
2. Disables ASLR inside the container
3. Compiles the vulnerable binary (`nocanary`)
4. Drops you into an interactive shell

---

## GDB with GEF Commands

GEF (GDB Enhanced Features) is already configured in the container.

### Starting GDB
```bash
gdb ./nocanary 
# to remove gef from automatically attaching
# gdb -nx ./nocanary 
```

#### Disassembly
```bash
# Disassemble a function
disassemble main
```

#### Setting Breakpoints
```bash
# Break at function
break main
b main

# Break at specific address
break *0x08049100
b *0x08049100

# List all breakpoints
info breakpoints

# Delete breakpoint
delete 1
delete         # deletes all breakpoints
```

#### Running and Stepping
```bash
# Run the program
run <arguments>
run $(python3 -c 'print("A"*30)')

# Continue execution
continue
c

# Step into (enters functions)
step
s

# Step over (executes function calls)
next
n

# Step one instruction
stepi
si

# Next instruction
nexti
ni
```

#### Examining Registers
```bash
# Show all registers (GEF)
registers

# Show specific registers
info registers
info registers eip
info registers esp ebp
i r

# Print register value
print $eip
print $esp
p/x $eax        # print in hex
```

#### Examining Memory/Stack
```bash
x/32x $esp
x/20wx $esp     # examine 20 words in hex starting at ESP
x/40wx $esp     # examine 40 words
x/s $esp        # as string
x/i $eip        # as instruction
x/10i $eip      # next 10 instructions

# GEF-specific commands
telescope $esp 20     # examine stack with GEF
dereference $esp 20
```

#### Viewing the Stack Frame
```bash
# Show stack frame info
info frame

# Show backtrace (call stack)
backtrace
bt

# Show stack with addresses
backtrace full
```

#### Pattern Generation (Finding Offset)
```bash
# Generate pattern (in GEF)
pattern create 100

# Find offset in pattern
pattern search
pattern offset 0x41614141
```

#### Other Useful Commands
```bash
# Show loaded libraries
info proc mappings

# Show function addresses
info functions
info address exploit

# Print value at address
print *(int*)0x08049100

# Set memory value
set {int}0xbffff000 = 0x41414141

# Exit GDB
quit
q
```

#### GEF-Specific Enhanced Commands
```bash
# Automatic context display (enabled by default)
context

# View all sections
vmmap

# Search for patterns in memory
search-pattern "Welcome"

# ROPgadget integration
ropper

# Checksec
checksec
```

---

## Compilation Flags

### The Compilation Command Used
```bash
gcc -m32 -ggdb -O0 -fno-stack-protector -no-pie nocanary.c -o nocanary
```

### Flag Breakdown

| Flag | Purpose |
|------|---------|
| `-m32` | Compile for 32-bit architecture (i386) |
| `-ggdb` | Include debugging information for GDB |
| `-O0` | Disable all optimizations (makes debugging easier) |
| `-fno-stack-protector` | **Disable stack canaries** (allows buffer overflow exploits) |
| `-no-pie` | **Disable Position Independent Executable** (fixed addresses) |
| `-o nocanary` | Output filename |

### Why These Flags Matter for Exploitation

- **`-m32`**: Creates a 32-bit binary with smaller addresses (easier to exploit)
- **`-fno-stack-protector`**: Removes canary values that detect buffer overflows
- **`-no-pie`**: Makes function addresses predictable and fixed
- **`-O0`**: Keeps code structure simple and predictable
- **`-ggdb`**: Allows us to debug with symbols and source code

### Verify Protections are Disabled
```bash
file nocanary
# Should show: ELF 32-bit LSB executable, Intel 80386

checksec --file=nocanary
# Should show: No canary found, No PIE, NX disabled/enabled
```

---

## Working with Docker Containers

### Opening Another Terminal in the Same Container

#### Method 1: Using docker exec (Recommended)
```bash
# In a NEW terminal on your HOST machine:

# First, find the container ID/name
docker ps

# Then connect to it
docker exec -it <container_id> /bin/bash

# Example:
docker exec -it 7a3f8b9c1d2e /bin/bash
```

#### Method 2: Using Container Name
```bash
# If you named your container
docker exec -it vuln32 /bin/bash
```

### Useful Docker Commands
```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Stop a container
docker stop <container_id>

# Remove a container
docker rm <container_id>

# Remove all stopped containers
docker container prune

# View container logs
docker logs <container_id>

# Copy files from container to host
docker cp <container_id>:/work/payload_1 ./payload_1

# Copy files from host to container
docker cp ./myfile.txt <container_id>:/work/
```

---

## Creating and Running Exploits

### Creating the Payload

#### Step 1: Generate the payload file
```bash
python3 payloadCreate1 > payload_1
```

#### Step 2: Verify the payload
```bash
# View payload in hex
xxd payload_1

# View payload size
ls -lh payload_1
```

### Running the Exploit

#### Basic Execution
```bash
./nocanary $(cat payload_1)
```

#### Alternative Methods
```bash
# Using command substitution
./nocanary $(python3 payloadCreate1)

# Using pipe (for interactive programs)
cat payload_1 | ./nocanary

# Using Python directly
./nocanary "$(python3 -c 'print("A"*24 + "\xa6\x91\x04\x08")')"
```


---




## Additional Resources

- **GEF Documentation**: https://hugsy.github.io/gef/
- **pwntools Documentation**: https://docs.pwntools.com/
- **x86 Assembly Reference**: https://www.felixcloutier.com/x86/

---


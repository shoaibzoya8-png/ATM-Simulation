# 🏧 SWIFT BANK ATM Simulation
### Assembly Language Project | Linux x86-64 NASM

![Platform](https://img.shields.io/badge/Platform-Linux%20x86--64-blue)
![Language](https://img.shields.io/badge/Language-NASM%20Assembly-red)
![Frontend](https://img.shields.io/badge/Frontend-HTML%20%7C%20CSS%20%7C%20JS-green)
![Backend](https://img.shields.io/badge/Bridge-Python%20Flask-yellow)

---

## 👥 Group Members
| Name | Roll No |
|------|---------|
| Zoya Shoaib | 249550 |
| Swail Kasher | — |

---

## 📌 Project Overview

SWIFT BANK ATM is a **fully functional ATM simulation** built using **x86-64 Linux Assembly Language (NASM)**. Unlike typical ATM simulations built in high-level languages, every core banking operation in this project is implemented at the **CPU instruction level** — using registers, memory segments, and system calls directly.

The project features a **real browser-based frontend** connected to the Assembly backend through a lightweight Python Flask bridge, making it both technically deep and visually presentable.

---

## 🎯 Features

| Feature | Description |
|--------|-------------|
| 🔐 PIN Login | 4-digit PIN authentication per account |
| 🔒 Account Locking | Auto-locks after 3 wrong PIN attempts |
| ⏱️ Auto Unlock | Account automatically unlocks after 30 seconds |
| 💳 Multiple Accounts | 3 separate bank accounts with individual PINs and balances |
| 💰 Balance Check | Real-time balance display |
| 💸 Cash Withdrawal | With denomination breakdown (1000 + 500 notes) |
| 📥 Cash Deposit | Instant balance update |
| 🔑 PIN Change | Secure PIN update functionality |
| 📋 Mini Statement | Last 5 transactions history |
| 🚫 Daily Limit | Rs. 25,000 daily withdrawal limit |
| 💻 Web Frontend | Real ATM-style browser interface |
| 🎬 Card Animation | ATM card insert animation on startup |

---

## 🏗️ Project Architecture

```
┌─────────────────────────────────────────┐
│           Browser Frontend              │
│        (HTML + CSS + JavaScript)        │
│    Real ATM screen with animations      │
└─────────────────┬───────────────────────┘
                  │  HTTP API calls
┌─────────────────▼───────────────────────┐
│         Python Flask Bridge             │
│     (app.py - Lightweight connector)    │
│   Routes requests, manages sessions     │
└─────────────────┬───────────────────────┘
                  │  Executes
┌─────────────────▼───────────────────────┐
│      x86-64 Linux Assembly (NASM)       │
│           (atm.asm → ./atm)             │
│  PIN verify • Balance • Withdraw •      │
│  Deposit • Denomination • Locking       │
└─────────────────────────────────────────┘
```

---

## ⚙️ Assembly Language — How It Works

This project uses **pure x86-64 Linux Assembly** compiled with NASM. Here's what happens at the CPU level:

| Operation | Assembly Instructions Used |
|-----------|---------------------------|
| PIN Verification | `CMP`, `JE`, `JNE` — compare registers directly |
| Account Locking | `INC`, `CMP`, `JGE` — increment and jump on condition |
| Balance Calculation | `ADD`, `SUB` — arithmetic on memory operands |
| Denomination Breakdown | `DIV` — divide amount by 1000, then 500 |
| Screen Output | `MOV rax, 1` + `syscall` — Linux write() system call |
| User Input | `MOV rax, 0` + `syscall` — Linux read() system call |
| Timer (Auto-unlock) | `MOV rax, 35` + `syscall` — Linux nanosleep() |
| Program Exit | `MOV rax, 60` + `syscall` — Linux exit() system call |

> ✅ **Zero external libraries** — every instruction is hand-written x86-64 Assembly.

---

## 🗂️ Project Structure

```
atm_project/
│
├── atm.asm          # Main Assembly source code (x86-64 NASM)
├── atm.o            # Compiled object file
├── atm              # Executable binary (Linux)
├── app.py           # Python Flask bridge server
└── index.html       # Web frontend (ATM UI)
```

---

## 🚀 How to Run

### Prerequisites
```bash
sudo apt update
sudo apt install nasm python3 python3-flask -y
```

### Step 1 — Compile Assembly
```bash
nasm -f elf64 atm.asm -o atm.o
ld atm.o -o atm
```

### Step 2 — Run Assembly Only (Terminal Mode)
```bash
./atm
```

### Step 3 — Run with Web Frontend
```bash
python3 app.py
```
Then open browser: **http://localhost:5000**

---

## 🔑 Default Account Credentials

| Account No | Account Name | PIN | Balance |
|-----------|-------------|-----|---------|
| 1001 | Zoya Shoaib | 1234 | Rs. 50,000 |
| 1002 | Swail Kasher | 4321 | Rs. 75,000 |
| 1003 | Ali Hassan | 1111 | Rs. 30,000 |

---

## 💡 What Makes This Project Unique

1. **Real Linux Assembly** — Not EMU8086 DOS emulation. Actual x86-64 binary running on Linux kernel.
2. **CPU-Level Operations** — PIN check, balance math, denomination calculation — all done with raw CPU instructions.
3. **Zero Library Dependency** — No C standard library. Every I/O operation uses Linux system calls directly.
4. **Web-Connected Assembly** — Assembly binary connected to a live browser frontend — rare combination.
5. **Real Security Logic** — Account locking and auto-unlock timer implemented without any framework.

---

## 📸 Screenshots

> Terminal Mode (Assembly)
```
  ╔══════════════════════════════════╗
  ║         SWIFT BANK ATM           ║
  ║     Assembly Language Project    ║
  ╚══════════════════════════════════╝

  Account: 1001  |  ZOYA SHOAIB
  Account: 1002  |  SWAIL KASHER
  Account: 1003  |  ALI HASSAN

  Select Account (1-3): _
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Core Logic | NASM x86-64 Assembly |
| Bridge | Python 3 + Flask |
| Frontend | HTML5, CSS3, Vanilla JavaScript |
| Platform | Linux (Ubuntu via WSL) |
| Compiler | NASM 3.x + GNU ld |

---

## 📚 Subject
**Computer Organization & Architecture** — Assembly Language Project  
Department of Computer Science

---

*Built with ❤️ using pure Assembly Language*

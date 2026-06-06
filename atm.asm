section .data
    ; ===== WELCOME ANIMATION =====
    anim1       db  "                                        ", 10, 0
    anim2       db  "   [                                ]  ", 10, 0
    anim3       db  "   [>>>>  INSERTING CARD...         ]  ", 10, 0
    anim4       db  "   [>>>>>>>>  PLEASE WAIT...        ]  ", 10, 0
    anim5       db  "   [>>>>>>>>>>>>>>>>  READING...    ]  ", 10, 0
    anim6       db  "   [================================]  ", 10, 0

    welcome     db  10, "  ╔══════════════════════════════════╗", 10
                db      "  ║         SWIFT BANK ATM           ║", 10
                db      "  ║     Assembly Language Project     ║", 10
                db      "  ╚══════════════════════════════════╝", 10, 0

    pin_prompt  db  10, "  Enter 4-digit PIN: ", 0
    wrong_pin   db  10, "  [!] Wrong PIN! ", 0
    attempts_l  db  "attempts left.", 10, 0
    locked_msg  db  10, "  [X] Account LOCKED! Too many wrong attempts.", 10
                db      "  [*] Please wait 30 seconds...", 10, 0
    unlocked_m  db  10, "  [*] Account unlocked! Try again.", 10, 0

    ; Account info
    acc_header  db  10, "  ╔══════════════════════════════════╗", 10, 0
    acc_footer  db      "  ╚══════════════════════════════════╝", 10, 0
    acc1_label  db      "  ║  Account: 1001  |  ZOYA SHOAIB   ║", 10, 0
    acc2_label  db      "  ║  Account: 1002  |  SWAIL KASHER  ║", 10, 0
    acc3_label  db      "  ║  Account: 1003  |  ALI HASSAN    ║", 10, 0
    sel_acc     db  10, "  Select Account (1-3): ", 0
    inv_acc     db  10, "  [!] Invalid account!", 10, 0

    menu_hdr    db  10, "  ╔══════════════════════════════════╗", 10
                db      "  ║           MAIN MENU              ║", 10
                db      "  ╠══════════════════════════════════╣", 10
                db      "  ║  1. Check Balance                ║", 10
                db      "  ║  2. Withdraw Cash                ║", 10
                db      "  ║  3. Deposit Cash                 ║", 10
                db      "  ║  4. Change PIN                   ║", 10
                db      "  ║  5. Mini Statement               ║", 10
                db      "  ║  6. Exit                         ║", 10
                db      "  ╚══════════════════════════════════╝", 10, 0
    menu_sel    db  "  Choose option: ", 0

    bal_label   db  10, "  Current Balance: Rs. ", 0
    newline     db  10, 0
    rupee_sym   db  " Rs.", 0

    wd_prompt   db  10, "  Enter amount to withdraw: Rs. ", 0
    wd_ok       db  10, "  [OK] Withdrawal successful!", 10, 0
    wd_err      db  10, "  [!] Insufficient balance!", 10, 0
    wd_lim      db  10, "  [!] Daily limit exceeded! Max Rs.25000/day", 10, 0
    wd_mul      db  10, "  [!] Amount must be multiple of 500!", 10, 0
    notes_1000  db  "  1000-note x ", 0
    notes_500   db  "  500-note  x ", 0

    dep_prompt  db  10, "  Enter amount to deposit: Rs. ", 0
    dep_ok      db  10, "  [OK] Deposit successful!", 10, 0

    pin_new1    db  10, "  Enter new PIN: ", 0
    pin_new2    db  "  Confirm new PIN: ", 0
    pin_mism    db  10, "  [!] PINs do not match!", 10, 0
    pin_chgd    db  10, "  [OK] PIN changed successfully!", 10, 0

    stmt_hdr    db  10, "  === MINI STATEMENT (Last 5 Txns) ===", 10, 0
    stmt_dep    db  "  DEP  Rs.", 0
    stmt_wd     db  "  WDR  Rs.", 0
    stmt_none   db  "  No transactions yet.", 10, 0

    bye_msg     db  10, "  Thank you for using SWIFT BANK ATM!", 10
               db       "  Please collect your card.", 10, 10, 0

    inv_opt     db  10, "  [!] Invalid option!", 10, 0
    press_any   db  10, "  Press ENTER to continue...", 0

section .bss
    ; Account data (3 accounts)
    ; Each account: PIN(4 bytes) + Balance(8 bytes) + DailyWD(8 bytes) + TxnCount(4 bytes) + Txns(5*12 bytes)
    acc1_pin    resd 1
    acc1_bal    resq 1
    acc1_dwd    resq 1      ; daily withdrawal
    acc1_txnc   resd 1
    acc1_txns   resb 60     ; 5 transactions * 12 bytes

    acc2_pin    resd 1
    acc2_bal    resq 1
    acc2_dwd    resq 1
    acc2_txnc   resd 1
    acc2_txns   resb 60

    acc3_pin    resd 1
    acc3_bal    resq 1
    acc3_dwd    resq 1
    acc3_txnc   resd 1
    acc3_txns   resb 60

    cur_acc     resd 1      ; current account index (1,2,3)
    lck_count   resd 1      ; wrong pin attempts

    input_buf   resb 32
    num_buf     resb 20
    tmp_num     resq 1

section .text
    global _start

_start:
    ; Initialize account data
    call init_accounts

    ; Show card animation
    call show_animation

    ; Show welcome
    mov rdi, welcome
    call print_str

    ; Account selection
    call select_account

    ; PIN login
    call login

    ; Main menu loop
    call main_menu

    ; Exit
    mov rax, 60
    xor rdi, rdi
    syscall

;; ─── INIT ACCOUNTS ───────────────────────────────────────
init_accounts:
    ; Account 1: PIN=1234, Balance=50000
    mov dword [acc1_pin], 1234
    mov qword [acc1_bal], 50000
    mov qword [acc1_dwd], 0
    mov dword [acc1_txnc], 0

    ; Account 2: PIN=4321, Balance=75000
    mov dword [acc2_pin], 4321
    mov qword [acc2_bal], 75000
    mov qword [acc2_dwd], 0
    mov dword [acc2_txnc], 0

    ; Account 3: PIN=1111, Balance=30000
    mov dword [acc3_pin], 1111
    mov qword [acc3_bal], 30000
    mov qword [acc3_dwd], 0
    mov dword [acc3_txnc], 0

    mov dword [lck_count], 0
    ret

;; ─── ANIMATION ───────────────────────────────────────────
show_animation:
    mov rdi, anim1
    call print_str
    call sleep_short
    mov rdi, anim2
    call print_str
    call sleep_short
    mov rdi, anim3
    call print_str
    call sleep_short
    mov rdi, anim4
    call print_str
    call sleep_short
    mov rdi, anim5
    call print_str
    call sleep_short
    mov rdi, anim6
    call print_str
    call sleep_short
    ret

sleep_short:
    ; nanosleep ~300ms
    sub rsp, 32
    mov qword [rsp], 0       ; seconds
    mov qword [rsp+8], 300000000  ; nanoseconds
    mov rax, 35
    mov rdi, rsp
    xor rsi, rsi
    syscall
    add rsp, 32
    ret

;; ─── SELECT ACCOUNT ──────────────────────────────────────
select_account:
    mov rdi, acc_header
    call print_str
    mov rdi, acc1_label
    call print_str
    mov rdi, acc2_label
    call print_str
    mov rdi, acc3_label
    call print_str
    mov rdi, acc_footer
    call print_str
    mov rdi, sel_acc
    call print_str

    call read_number        ; rax = account number
    cmp rax, 1
    jl  .invalid
    cmp rax, 3
    jg  .invalid
    mov [cur_acc], eax
    ret
.invalid:
    mov rdi, inv_acc
    call print_str
    jmp select_account

;; ─── LOGIN ───────────────────────────────────────────────
login:
    mov rdi, pin_prompt
    call print_str
    call read_number        ; rax = entered PIN
    ; Save entered PIN (in eax) then get stored PIN
    mov ecx, eax            ; ecx = entered PIN

    ; Get stored PIN based on cur_acc
    call get_stored_pin     ; returns in ebx

    ; Compare only lower 32 bits
    cmp ecx, ebx
    je  .correct

    ; Wrong PIN
    inc dword [lck_count]
    cmp dword [lck_count], 3
    jge .locked

    mov rdi, wrong_pin
    call print_str
    mov rax, 3
    sub eax, [lck_count]
    call print_num
    mov rdi, attempts_l
    call print_str
    jmp login

.locked:
    mov rdi, locked_msg
    call print_str
    call sleep_30sec
    mov dword [lck_count], 0
    mov rdi, unlocked_m
    call print_str
    jmp login

.correct:
    mov dword [lck_count], 0
    ret

sleep_30sec:
    sub rsp, 32
    mov qword [rsp], 30
    mov qword [rsp+8], 0
    mov rax, 35
    mov rdi, rsp
    xor rsi, rsi
    syscall
    add rsp, 32
    ret

get_stored_pin:
    mov eax, [cur_acc]
    cmp eax, 1
    je  .acc1
    cmp eax, 2
    je  .acc2
    mov ebx, [acc3_pin]
    ret
.acc1:
    mov ebx, [acc1_pin]
    ret
.acc2:
    mov ebx, [acc2_pin]
    ret

;; ─── MAIN MENU ───────────────────────────────────────────
main_menu:
    mov rdi, menu_hdr
    call print_str
    mov rdi, menu_sel
    call print_str
    call read_number

    cmp rax, 1
    je  .balance
    cmp rax, 2
    je  .withdraw
    cmp rax, 3
    je  .deposit
    cmp rax, 4
    je  .pin_change
    cmp rax, 5
    je  .statement
    cmp rax, 6
    je  .exit
    mov rdi, inv_opt
    call print_str
    jmp main_menu

.balance:
    call check_balance
    jmp main_menu
.withdraw:
    call do_withdraw
    jmp main_menu
.deposit:
    call do_deposit
    jmp main_menu
.pin_change:
    call change_pin
    jmp main_menu
.statement:
    call mini_statement
    jmp main_menu
.exit:
    mov rdi, bye_msg
    call print_str
    ret

;; ─── CHECK BALANCE ───────────────────────────────────────
check_balance:
    mov rdi, bal_label
    call print_str
    call get_balance        ; rax = balance
    call print_num
    mov rdi, newline
    call print_str
    ret

get_balance:
    mov eax, [cur_acc]
    cmp eax, 1
    je  .a1
    cmp eax, 2
    je  .a2
    mov rax, [acc3_bal]
    ret
.a1:
    mov rax, [acc1_bal]
    ret
.a2:
    mov rax, [acc2_bal]
    ret

;; ─── WITHDRAW ────────────────────────────────────────────
do_withdraw:
    mov rdi, wd_prompt
    call print_str
    call read_number        ; rax = amount
    mov [tmp_num], rax

    ; Check multiple of 500
    mov rbx, 500
    xor rdx, rdx
    div rbx
    test rdx, rdx
    jnz .not_mul

    ; Check daily limit (25000)
    call get_daily_wd       ; rax = daily withdrawn so far
    mov rbx, [tmp_num]
    add rax, rbx
    cmp rax, 25000
    jg  .limit_exc

    ; Check balance
    call get_balance        ; rax = balance
    cmp rax, [tmp_num]
    jl  .insuf

    ; Deduct balance
    call get_balance
    sub rax, [tmp_num]
    call set_balance

    ; Update daily withdrawal
    call get_daily_wd
    add rax, [tmp_num]
    call set_daily_wd

    ; Save transaction
    mov rax, [tmp_num]
    mov rbx, 0              ; 0 = withdrawal
    call save_txn

    mov rdi, wd_ok
    call print_str

    ; Show denomination
    mov rax, [tmp_num]
    call show_denomination
    ret

.not_mul:
    mov rdi, wd_mul
    call print_str
    ret
.limit_exc:
    mov rdi, wd_lim
    call print_str
    ret
.insuf:
    mov rdi, wd_err
    call print_str
    ret

show_denomination:
    ; rax = amount
    push rax
    mov rdi, newline
    call print_str

    ; 1000-note count
    pop rax
    push rax
    mov rbx, 1000
    xor rdx, rdx
    div rbx
    push rax            ; quotient = 1000-notes
    push rdx            ; remainder

    mov rdi, notes_1000
    call print_str
    pop rdx
    pop rax
    push rdx
    call print_num
    mov rdi, newline
    call print_str

    ; 500-note count
    pop rax             ; remainder
    mov rbx, 500
    xor rdx, rdx
    div rbx
    push rax
    mov rdi, notes_500
    call print_str
    pop rax
    call print_num
    mov rdi, newline
    call print_str
    ret

get_daily_wd:
    mov eax, [cur_acc]
    cmp eax, 1
    je  .a1
    cmp eax, 2
    je  .a2
    mov rax, [acc3_dwd]
    ret
.a1:
    mov rax, [acc1_dwd]
    ret
.a2:
    mov rax, [acc2_dwd]
    ret

set_daily_wd:
    ; rax = new daily wd
    mov ecx, [cur_acc]
    cmp ecx, 1
    je  .a1
    cmp ecx, 2
    je  .a2
    mov [acc3_dwd], rax
    ret
.a1:
    mov [acc1_dwd], rax
    ret
.a2:
    mov [acc2_dwd], rax
    ret

set_balance:
    ; rax = new balance
    mov ecx, [cur_acc]
    cmp ecx, 1
    je  .a1
    cmp ecx, 2
    je  .a2
    mov [acc3_bal], rax
    ret
.a1:
    mov [acc1_bal], rax
    ret
.a2:
    mov [acc2_bal], rax
    ret

;; ─── DEPOSIT ─────────────────────────────────────────────
do_deposit:
    mov rdi, dep_prompt
    call print_str
    call read_number
    mov [tmp_num], rax

    call get_balance
    add rax, [tmp_num]
    call set_balance

    mov rax, [tmp_num]
    mov rbx, 1              ; 1 = deposit
    call save_txn

    mov rdi, dep_ok
    call print_str
    ret

;; ─── CHANGE PIN ──────────────────────────────────────────
change_pin:
    mov rdi, pin_new1
    call print_str
    call read_number
    push rax

    mov rdi, pin_new2
    call print_str
    call read_number
    pop rbx

    cmp rax, rbx
    jne .mismatch

    ; Save new PIN
    mov ecx, [cur_acc]
    cmp ecx, 1
    je  .a1
    cmp ecx, 2
    je  .a2
    mov [acc3_pin], eax
    jmp .done
.a1:
    mov [acc1_pin], eax
    jmp .done
.a2:
    mov [acc2_pin], eax
.done:
    mov rdi, pin_chgd
    call print_str
    ret
.mismatch:
    mov rdi, pin_mism
    call print_str
    ret

;; ─── MINI STATEMENT ──────────────────────────────────────
mini_statement:
    mov rdi, stmt_hdr
    call print_str

    ; Get txn count for current account
    call get_txn_count      ; rax = count
    test rax, rax
    jz  .no_txns

    ; Print last 5 (or fewer)
    mov rcx, rax
    cmp rcx, 5
    jle .print_loop
    mov rcx, 5
.print_loop:
    push rcx
    ; Get transaction rcx-1 index
    dec rcx
    call get_txn            ; rax=amount, rbx=type(0=wd,1=dep)
    test rbx, rbx
    jnz .is_dep
    mov rdi, stmt_wd
    jmp .print_amt
.is_dep:
    mov rdi, stmt_dep
.print_amt:
    call print_str
    call print_num
    mov rdi, newline
    call print_str
    pop rcx
    loop .print_loop
    ret
.no_txns:
    mov rdi, stmt_none
    call print_str
    ret

get_txn_count:
    mov eax, [cur_acc]
    cmp eax, 1
    je  .a1
    cmp eax, 2
    je  .a2
    mov eax, [acc3_txnc]
    ret
.a1:
    mov eax, [acc1_txnc]
    ret
.a2:
    mov eax, [acc2_txnc]
    ret

get_txn:
    ; rcx = index, returns rax=amount, rbx=type
    push rcx
    call get_txn_base       ; rdi = base addr
    pop rcx
    imul rcx, 12
    add rdi, rcx
    mov rax, [rdi]
    mov rbx, [rdi+8]
    ret

get_txn_base:
    mov eax, [cur_acc]
    cmp eax, 1
    je  .a1
    cmp eax, 2
    je  .a2
    lea rdi, [acc3_txns]
    ret
.a1:
    lea rdi, [acc1_txns]
    ret
.a2:
    lea rdi, [acc2_txns]
    ret

save_txn:
    ; rax = amount, rbx = type
    push rax
    push rbx
    call get_txn_count      ; rax = count
    mov rcx, rax
    cmp rcx, 5
    jl  .has_space
    ; Shift transactions left
    call get_txn_base
    mov rsi, rdi
    add rsi, 12
    mov rcx, 4
    imul rcx, 12
    rep movsb
    mov rcx, 4
    jmp .save_at
.has_space:
    call get_txn_base
    imul rcx, 12
    add rdi, rcx
    ; increment count
    call get_txn_count
    inc rax
    call set_txn_count
    call get_txn_count
    dec rax
    mov rcx, rax
    call get_txn_base
    imul rcx, 12
    add rdi, rcx
.save_at:
    pop rbx
    pop rax
    mov [rdi], rax
    mov [rdi+8], rbx
    ret

set_txn_count:
    ; rax = new count
    mov ecx, [cur_acc]
    cmp ecx, 1
    je  .a1
    cmp ecx, 2
    je  .a2
    mov [acc3_txnc], eax
    ret
.a1:
    mov [acc1_txnc], eax
    ret
.a2:
    mov [acc2_txnc], eax
    ret

;; ─── UTILITIES ───────────────────────────────────────────
print_str:
    ; rdi = string addr
    push rdi
    push rcx
    ; strlen
    mov rcx, 0
.len_loop:
    cmp byte [rdi+rcx], 0
    je  .len_done
    inc rcx
    jmp .len_loop
.len_done:
    mov rdx, rcx
    mov rsi, rdi
    mov rax, 1
    mov rdi, 1
    syscall
    pop rcx
    pop rdi
    ret

read_number:
    ; reads a number from stdin, returns in rax
    mov rax, 0
    mov rdi, 0
    lea rsi, [input_buf]
    mov rdx, 16
    syscall

    lea rsi, [input_buf]
    xor rax, rax
    xor rcx, rcx
.parse:
    movzx rcx, byte [rsi]
    cmp rcx, 10
    je  .done
    cmp rcx, 0
    je  .done
    sub rcx, '0'
    cmp rcx, 0
    jl  .next
    cmp rcx, 9
    jg  .next
    imul rax, 10
    add rax, rcx
.next:
    inc rsi
    jmp .parse
.done:
    ret

print_num:
    ; rax = number to print
    lea rdi, [num_buf]
    add rdi, 19
    mov byte [rdi], 0
    mov rbx, 10
    test rax, rax
    jnz .convert
    dec rdi
    mov byte [rdi], '0'
    jmp .print
.convert:
    test rax, rax
    jz  .print
    dec rdi
    xor rdx, rdx
    div rbx
    add dl, '0'
    mov [rdi], dl
    jmp .convert
.print:
    ; print from rdi
    push rdi
    mov rcx, 0
.strlen2:
    cmp byte [rdi+rcx], 0
    je  .do_print
    inc rcx
    jmp .strlen2
.do_print:
    mov rdx, rcx
    mov rsi, rdi
    mov rax, 1
    mov rdi, 1
    syscall
    pop rdi
    ret
    
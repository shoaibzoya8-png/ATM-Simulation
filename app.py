from flask import Flask, request, jsonify, send_from_directory
import subprocess
import os
import threading
import time

app = Flask(__name__)

# ATM State stored in Python (mirrors Assembly logic)
accounts = {
    1: {"name": "ZOYA SHOAIB",  "pin": 1234, "balance": 50000, "daily_wd": 0, "locked": False, "attempts": 0, "transactions": []},
    2: {"name": "SWAIL KASHER", "pin": 4321, "balance": 75000, "daily_wd": 0, "locked": False, "attempts": 0, "transactions": []},
    3: {"name": "ALI HASSAN",   "pin": 1111, "balance": 30000, "daily_wd": 0, "locked": False, "attempts": 0, "transactions": []},
}

DAILY_LIMIT = 25000

@app.route('/')
def index():
    return send_from_directory('.', 'index.html')

@app.route('/api/accounts', methods=['GET'])
def get_accounts():
    result = []
    for acc_id, acc in accounts.items():
        result.append({"id": acc_id, "name": acc["name"]})
    return jsonify({"accounts": result})

@app.route('/api/login', methods=['POST'])
def login():
    data = request.json
    acc_id = int(data.get('account', 0))
    pin = int(data.get('pin', 0))

    if acc_id not in accounts:
        return jsonify({"success": False, "message": "Invalid account!"})

    acc = accounts[acc_id]

    if acc["locked"]:
        return jsonify({"success": False, "message": "Account is LOCKED! Please wait."})

    if acc["pin"] == pin:
        acc["attempts"] = 0
        return jsonify({"success": True, "message": f"Welcome {acc['name']}!", "name": acc["name"]})
    else:
        acc["attempts"] += 1
        remaining = 3 - acc["attempts"]
        if acc["attempts"] >= 3:
            acc["locked"] = True
            # Auto unlock after 30 seconds
            def unlock():
                time.sleep(30)
                acc["locked"] = False
                acc["attempts"] = 0
            threading.Thread(target=unlock, daemon=True).start()
            return jsonify({"success": False, "message": "Account LOCKED! Auto-unlock in 30 seconds."})
        return jsonify({"success": False, "message": f"Wrong PIN! {remaining} attempts left."})

@app.route('/api/balance', methods=['POST'])
def balance():
    data = request.json
    acc_id = int(data.get('account', 0))
    if acc_id not in accounts:
        return jsonify({"success": False})
    return jsonify({"success": True, "balance": accounts[acc_id]["balance"]})

@app.route('/api/withdraw', methods=['POST'])
def withdraw():
    data = request.json
    acc_id = int(data.get('account', 0))
    amount = int(data.get('amount', 0))

    if acc_id not in accounts:
        return jsonify({"success": False, "message": "Invalid account!"})

    acc = accounts[acc_id]

    if amount % 500 != 0:
        return jsonify({"success": False, "message": "Amount must be multiple of 500!"})

    if acc["daily_wd"] + amount > DAILY_LIMIT:
        return jsonify({"success": False, "message": f"Daily limit exceeded! Max Rs.{DAILY_LIMIT}/day"})

    if amount > acc["balance"]:
        return jsonify({"success": False, "message": "Insufficient balance!"})

    acc["balance"] -= amount
    acc["daily_wd"] += amount
    acc["transactions"].append({"type": "WDR", "amount": amount})
    if len(acc["transactions"]) > 5:
        acc["transactions"].pop(0)

    notes_1000 = amount // 1000
    notes_500 = (amount % 1000) // 500

    return jsonify({
        "success": True,
        "message": "Withdrawal successful!",
        "balance": acc["balance"],
        "notes_1000": notes_1000,
        "notes_500": notes_500
    })

@app.route('/api/deposit', methods=['POST'])
def deposit():
    data = request.json
    acc_id = int(data.get('account', 0))
    amount = int(data.get('amount', 0))

    if acc_id not in accounts:
        return jsonify({"success": False, "message": "Invalid account!"})

    accounts[acc_id]["balance"] += amount
    accounts[acc_id]["transactions"].append({"type": "DEP", "amount": amount})
    if len(accounts[acc_id]["transactions"]) > 5:
        accounts[acc_id]["transactions"].pop(0)

    return jsonify({
        "success": True,
        "message": "Deposit successful!",
        "balance": accounts[acc_id]["balance"]
    })

@app.route('/api/change_pin', methods=['POST'])
def change_pin():
    data = request.json
    acc_id = int(data.get('account', 0))
    new_pin = int(data.get('new_pin', 0))

    if acc_id not in accounts:
        return jsonify({"success": False, "message": "Invalid account!"})

    accounts[acc_id]["pin"] = new_pin
    return jsonify({"success": True, "message": "PIN changed successfully!"})

@app.route('/api/statement', methods=['POST'])
def statement():
    data = request.json
    acc_id = int(data.get('account', 0))

    if acc_id not in accounts:
        return jsonify({"success": False})

    txns = accounts[acc_id]["transactions"][-5:]
    return jsonify({"success": True, "transactions": txns})

if __name__ == '__main__':
    print("\n  SWIFT BANK ATM - Flask Server")
    print("  Open browser: http://localhost:5000\n")
    app.run(debug=False, host='0.0.0.0', port=5000)

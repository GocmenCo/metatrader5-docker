#!/usr/bin/env python3
import argparse
import json
import sys
import time
from siliconmetatrader5 import MetaTrader5

def main():
    parser = argparse.ArgumentParser(description="Get MT5 account info")
    parser.add_argument("-v", "--verbose", action="store_true", help="Print verbose output")
    args = parser.parse_args()

    max_attempts = 20  # More attempts with longer waits

    for attempt in range(max_attempts):
        try:
            mt5 = MetaTrader5(host="localhost", port=8001)
            if mt5.initialize():
                break
        except Exception as e:
            pass

        if attempt < max_attempts - 1:
            time.sleep(3)
        else:
            print(json.dumps({"error": "Failed to connect to MT5 after all attempts"}))
            sys.exit(1)

    # Get account info
    account = mt5.account_info()

    if account is None:
        error = mt5.last_error()
        print(json.dumps({"error": f"Failed to get account info: {error}"}))
        mt5.shutdown()
        sys.exit(1)

    data = {
        "login": account.login,
        "server": account.server,
        "name": account.name,
        "currency": account.currency,
        "balance": account.balance,
        "equity": account.equity,
        "profit": account.profit,
        "margin": account.margin,
        "margin_free": account.margin_free,
        "margin_level": account.margin_level if account.margin_level else None,
        "leverage": account.leverage,
        "trade_mode": ["demo", "contest", "real"][account.trade_mode] if account.trade_mode in [0, 1, 2] else "unknown"
    }

    print(json.dumps(data, indent=2))
    mt5.shutdown()

if __name__ == "__main__":
    main()

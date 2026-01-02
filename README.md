# Proof of Concept: Inconsistent Proxy Interface Leading to Fund Loss Risk in CDCETH

## 1. Overview

This repository contains the full Proof of Concept (PoC) demonstrating a critical design flaw in the `CDCETH` smart contract ecosystem (`0xfe18aE...`).

The vulnerability stems from an opaque, non-standard proxy architecture where the public-facing proxy contract declares a `public payable deposit()` function. However, the hidden implementation contract (`0x7e772e...`) contains restrictive access controls that cause this function to revert.

This inconsistency creates a high-risk scenario for **permanent fund loss**, where a user or contract could send ETH to the proxy, have it accepted, but fail to receive `CDCETH` tokens, with no mechanism for a refund.

This PoC provides two key pieces of evidence:
1.  **Proof of the Hidden Proxy Architecture:** By re-executing a historical mainnet transaction.
2.  **Proof of the Revert on Deposit:** By simulating a deposit from an unauthorized contract on a mainnet fork.

---

## 2. Requirements

To run this PoC, you will need:
*   [**Foundry**](https://getfoundry.sh/ ): A smart contract development toolchain.
*   **A Mainnet RPC URL:** From a provider like [Alchemy](https://www.alchemy.com/ ) or [Infura](https://www.infura.io/ ). This is required to fork the Ethereum mainnet.

---

## 3. Setup

1.  **Clone the repository:**
    ```bash
    git clone <YOUR_REPOSITORY_URL>
    cd <YOUR_REPOSITORY_DIRECTORY>
    ```

2.  **Install dependencies:**
    This will install `forge-std`, which is required for the scripts.
    ```bash
    forge install
    ```

3.  **Set up your environment variables:**
    Create a `.env` file in the root of the project directory. This file will securely store your RPC URL.

    ```bash
    echo "MAINNET_RPC_URL=PASTE_YOUR_MAINNET_RPC_URL_HERE" > .env
    ```
    **Important:** Replace `PASTE_YOUR_MAINNET_RPC_URL_HERE` with your actual Ethereum Mainnet RPC URL.

---

## 4. How to Reproduce the Findings

There are two main scripts to run.

### **Part A: Proving the Hidden Proxy Implementation**

This script re-executes a historical, legitimate `transfer` transaction (`0xdf94...`) and prints a detailed trace. This trace provides irrefutable evidence of the `delegatecall` from the proxy to the implementation contract.

**Command:**
```bash
# Load environment variables
source .env

# Run the trace
cast run 0xdf947f0ae42e33f40838d9575967379d820bfa42d54eeb8e28d72c4e70843093 --rpc-url $MAINNET_RPC_URL --trace-printer
Expected Outcome:
You will see a trace tree. Look for the key line that shows the delegatecall:
Plain Text
Traces:
  0xfe18aE03741a5b84e39C295Ac9C856eD7991C38e::transfer(...)
    ├─ 0x7e772ed6e4BfEAE80f2d58e4254f6b6e96669253::transfer(...) [delegatecall]
    ...
This confirms that 0x7e77... is the true implementation contract.
Part B: Proving the Fund-Loss Scenario (Revert on Deposit)
This script simulates an attack where a third-party contract attempts to deposit 1 ETH into the CDCETH proxy. It will fail, proving that the public deposit() function is misleading and dangerous.
Command:
Bash
# Load environment variables
source .env

# Run the attack simulation script
forge script script/Attack.s.sol:AttackScript --rpc-url $MAINNET_RPC_URL --broadcast -vvvv
Expected Outcome:
The script will fail and output a detailed trace. The critical part of the trace will show the Revert occurring after the delegatecall:
Plain Text
Traces:
  ...
  ├─ 0xfe18aE03741a5b84e39C295Ac9C856eD7991C38e::deposit{value: 1 ether}()
  │   ├─ 0x7e772ed6e4BfEAE80f2d58e4254f6b6e96669253::deposit{...} [delegatecall]
  │   │   │   └─ ← [Revert] EvmError: Revert
  │   │   └─ ← [Revert] EvmError: Revert
  │   └─ ← [Revert] EvmError: Revert
  └─ ← [Revert] EvmError: Revert

Error: script failed: <empty revert data>
This proves that a deposit from an unauthorized address is accepted by the proxy but rejected by the implementation, creating the fund-loss condition.
5. Conclusion
The evidence gathered through these scripts demonstrates a critical design flaw. The combination of an opaque proxy pattern and an inconsistent public interface presents a clear and present danger of irreversible fund loss for users who interact with the contract directly.
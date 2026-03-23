# ERC-20 Custom Token with Tokenomics

A custom ERC-20 token built with Solidity and OpenZeppelin, 
deployed on the Ethereum Sepolia testnet.

## Features
- 🔥 Automatic burn on every transfer (2%)
- 💰 Tax fee sent to treasury wallet (3%)
- 🪙 Owner controlled mint function
- ✅ Fee exclusion system for specific wallets
- 🔒 Adjustable fees with safety cap (max 10%)

## Tech Stack
- Solidity 0.8.20
- OpenZeppelin Contracts
- Remix IDE
- Ethereum Sepolia Testnet

## Contract Details
- **Network:** Ethereum Sepolia Testnet
- **Contract Address:** 0x529947f3D24e7E50248C3c708B3053b9782961de
- **Token Name:** MyToken
- **Symbol:** MTK
- **Total Supply:** 1,000,000 MTK

## Live Contract
View on Etherscan:
https://sepolia.etherscan.io/address/0x529947f3D24e7E50248C3c708B3053b9782961de

## How It Works
Every transfer automatically:
- Burns 2% of the amount
- Sends 3% to the treasury wallet
- Recipient receives the remaining 95%

## Functions
| Function | Description |
|---|---|
| `mint` | Owner can mint new tokens |
| `setBurnFee` | Owner can adjust burn fee |
| `setTaxFee` | Owner can adjust tax fee |
| `setTaxWallet` | Owner can change tax wallet |
| `setExcludedFromFee` | Owner can exclude wallets from fees |

## License
MIT

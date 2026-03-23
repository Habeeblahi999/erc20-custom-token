// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract CustomToken is ERC20, Ownable {
    // ── Tokenomics (in basis points: 100 = 1%) ──
    uint256 public burnFee = 200;     // 2% burn
    uint256 public taxFee  = 300;     // 3% tax
    uint256 public constant MAX_FEE = 1000; // 10% max total fee

    address public taxWallet;

    // Addresses excluded from fees (e.g. owner, DEX pairs)
    mapping(address => bool) public isExcludedFromFee;

    // ── Events ──
    event BurnFeeUpdated(uint256 newFee);
    event TaxFeeUpdated(uint256 newFee);
    event TaxWalletUpdated(address newWallet);
    event ExcludedFromFee(address account, bool excluded);

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply,
        address taxWallet_
    ) ERC20(name_, symbol_) Ownable(msg.sender) {
        require(taxWallet_ != address(0), "Invalid tax wallet");
        taxWallet = taxWallet_;

        // Exclude owner and contract from fees
        isExcludedFromFee[msg.sender] = true;
        isExcludedFromFee[address(this)] = true;

        _mint(msg.sender, initialSupply * 10 ** decimals());
    }

    // ── Override transfer to apply tokenomics ──
    function _update(
        address from,
        address to,
        uint256 amount
    ) internal override {
        // Skip fees for minting, burning, or excluded addresses
        if (
            from == address(0) ||
            to == address(0) ||
            isExcludedFromFee[from] ||
            isExcludedFromFee[to]
        ) {
            super._update(from, to, amount);
            return;
        }

        uint256 burnAmount = (amount * burnFee) / 10000;
        uint256 taxAmount  = (amount * taxFee)  / 10000;
        uint256 sendAmount = amount - burnAmount - taxAmount;

        // Send tax to treasury
        if (taxAmount > 0) {
            super._update(from, taxWallet, taxAmount);
        }

        // Burn tokens
        if (burnAmount > 0) {
            super._update(from, address(0), burnAmount);
        }

        // Send remainder to recipient
        super._update(from, to, sendAmount);
    }

    // ── Owner functions ──

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    function setBurnFee(uint256 newFee) external onlyOwner {
        require(newFee + taxFee <= MAX_FEE, "Total fee too high");
        burnFee = newFee;
        emit BurnFeeUpdated(newFee);
    }

    function setTaxFee(uint256 newFee) external onlyOwner {
        require(burnFee + newFee <= MAX_FEE, "Total fee too high");
        taxFee = newFee;
        emit TaxFeeUpdated(newFee);
    }

    function setTaxWallet(address newWallet) external onlyOwner {
        require(newWallet != address(0), "Invalid address");
        taxWallet = newWallet;
        emit TaxWalletUpdated(newWallet);
    }

    function setExcludedFromFee(address account, bool excluded) external onlyOwner {
        isExcludedFromFee[account] = excluded;
        emit ExcludedFromFee(account, excluded);
    }
}
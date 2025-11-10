// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract CorporateVault is Ownable {
    // Multi-sig approvers
    address[] public approvers;
    uint256 public requiredApprovals;
    mapping(bytes32 => uint256) public approvals;

    struct Payment {
        address token;
        address[] recipients;
        uint256[] amounts;
        bool executed;
    }

    Payment[] public payments;
    IERC20 public stablecoin;

    // Events
    event PaymentSubmitted(uint256 paymentId, address[] recipients, uint256[] amounts);
    event PaymentExecuted(uint256 paymentId);
    event DepositUSDx(address from, uint256 amount);

    constructor(
        address[] memory _approvers,
        uint256 _requiredApprovals,
        address _stablecoinAddress
    ) Ownable(msg.sender) {
        approvers = _approvers;
        requiredApprovals = _requiredApprovals;
        stablecoin = IERC20(_stablecoinAddress);
    }

    // Deposit USDx
    function depositUSDx(uint256 amount) external {
        stablecoin.transferFrom(msg.sender, address(this), amount);
        emit DepositUSDx(msg.sender, amount);
    }

    // Submit batch payment
    function submitBatchPayment(address[] calldata recipients, uint256[] calldata amounts) external returns (uint256) {
        require(recipients.length == amounts.length, "Recipients & amounts mismatch");
        payments.push(Payment(address(stablecoin), recipients, amounts, false));
        uint256 paymentId = payments.length - 1;
        emit PaymentSubmitted(paymentId, recipients, amounts);
        return paymentId;
    }

    // Approve payment
    function approvePayment(uint256 paymentId) external {
        require(isApprover(msg.sender), "Not authorized");
        bytes32 approvalKey = keccak256(abi.encode(paymentId, msg.sender));
        require(approvals[approvalKey] == 0, "Already approved");

        approvals[approvalKey] = 1;

        if (countApprovals(paymentId) >= requiredApprovals) {
            executePayment(paymentId);
        }
    }

    // Execute batch payment
    function executePayment(uint256 paymentId) internal {
        Payment storage p = payments[paymentId];
        require(!p.executed, "Already executed");

        uint256 totalAmount = 0;
        for (uint i = 0; i < p.amounts.length; i++) {
            totalAmount += p.amounts[i];
        }
        require(stablecoin.balanceOf(address(this)) >= totalAmount, "Insufficient USDx");

        for (uint i = 0; i < p.recipients.length; i++) {
            stablecoin.transfer(p.recipients[i], p.amounts[i]);
        }

        p.executed = true;
        emit PaymentExecuted(paymentId);
    }

    // Helper functions
    function isApprover(address user) internal view returns (bool) {
        for (uint i = 0; i < approvers.length; i++) {
            if (approvers[i] == user) return true;
        }
        return false;
    }

    function countApprovals(uint256 paymentId) internal view returns (uint256 count) {
        for (uint i = 0; i < approvers.length; i++) {
            if (approvals[keccak256(abi.encode(paymentId, approvers[i]))] == 1) count++;
        }
    }
}

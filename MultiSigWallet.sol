// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSigWallet {
    address[] private owners;
    mapping(address => bool) public isOwner;
    uint256 public immutable requiredApprovals;

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 approvalCount;
        address creator;
    }
    Transaction[] private transactions;
    mapping(uint256 => mapping(address => bool)) public isApproved;

    event Deposit(address indexed sender, uint256 amount);
    event TransactionSubmitted(uint256 indexed txId, address indexed creator, address indexed to, uint256 value);
    event TransactionApproved(uint256 indexed txId, address indexed owner);
    event ApprovalRevoked(uint256 indexed txId, address indexed owner);
    event TransactionExecuted(uint256 indexed txId, address indexed executor);

    modifier onlyOwner() { require(isOwner[msg.sender], "Not an owner"); _; }

    constructor(address[] memory _owners, uint256 _requiredApprovals) {
        require(_owners.length >= 2 && _owners.length <= 10, "Owners must be 2-10");
        require(_requiredApprovals >= 1 && _requiredApprovals <= _owners.length, "Invalid threshold");
        for (uint256 i = 0; i < _owners.length; i++) {
            address owner = _owners[i];
            require(owner != address(0), "Invalid owner");
            require(!isOwner[owner], "Duplicate owner");
            isOwner[owner] = true;
            owners.push(owner);
        }
        requiredApprovals = _requiredApprovals;
    }

    receive() external payable { emit Deposit(msg.sender, msg.value); }

    function getOwners() external view returns (address[] memory) { return owners; }
    function getTransactionCount() external view returns (uint256) { return transactions.length; }
    function getWalletBalance() external view returns (uint256) { return address(this).balance; }

    function submitTransaction(address to, uint256 value, bytes calldata data) external onlyOwner {
        require(to != address(0), "Invalid recipient");
        require(value > 0 || data.length > 0, "Empty transaction");
        uint256 txId = transactions.length;
        transactions.push(Transaction({to: to, value: value, data: data, executed: false, approvalCount: 0, creator: msg.sender}));
        emit TransactionSubmitted(txId, msg.sender, to, value);
    }

    function approveTransaction(uint256 txId) external onlyOwner {
        require(txId < transactions.length, "Transaction does not exist");
        Transaction storage txn = transactions[txId];
        require(!txn.executed, "Already executed");
        require(!isApproved[txId][msg.sender], "Already approved");
        isApproved[txId][msg.sender] = true;
        txn.approvalCount++;
        emit TransactionApproved(txId, msg.sender);
    }

    function revokeApproval(uint256 txId) external onlyOwner {
        require(txId < transactions.length, "Transaction does not exist");
        Transaction storage txn = transactions[txId];
        require(!txn.executed, "Already executed");
        require(isApproved[txId][msg.sender], "Not approved yet");
        isApproved[txId][msg.sender] = false;
        txn.approvalCount--;
        emit ApprovalRevoked(txId, msg.sender);
    }

    function executeTransaction(uint256 txId) external onlyOwner {
        require(txId < transactions.length, "Transaction does not exist");
        Transaction storage txn = transactions[txId];
        require(!txn.executed, "Already executed");
        require(txn.approvalCount >= requiredApprovals, "Not enough approvals");
        require(address(this).balance >= txn.value, "Insufficient wallet balance");
        txn.executed = true;
        (bool success, ) = txn.to.call{value: txn.value}(txn.data);
        require(success, "Transaction failed");
        emit TransactionExecuted(txId, msg.sender);
    }

    function getTransaction(uint256 txId) external view returns (address to, uint256 value, bytes memory data, bool executed, uint256 approvalCount, address creator) {
        require(txId < transactions.length, "Transaction does not exist");
        Transaction storage txn = transactions[txId];
        return (txn.to, txn.value, txn.data, txn.executed, txn.approvalCount, txn.creator);
    }

    function getApprovers(uint256 txId) external view returns (address[] memory) {
        require(txId < transactions.length, "Transaction does not exist");
        address[] memory result = new address[](transactions[txId].approvalCount);
        uint256 index = 0;
        for (uint256 i = 0; i < owners.length; i++) {
            if (isApproved[txId][owners[i]]) result[index++] = owners[i];
        }
        return result;
    }
}

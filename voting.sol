// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Voting {
    address payable public owner;
    mapping(string => uint) private votesReceived;
    mapping(address => bool) public hasVoted;
    string[] public candidateList;
    bool public isElectionActive;

    event VoteCasted(address voter, string candidate);
    event ElectionStarted();
    event ElectionEnded();
    event CandidateAdded(string candidate);
    event DonationReceived(address donor, uint amount);
    event FundsWithdrawn(uint amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this");
        _;
    }

    modifier electionOngoing() {
        require(isElectionActive, "Election is not active");
        _;
    }

    constructor(string[] memory candidateNames) {
        owner = payable(msg.sender);
        candidateList = candidateNames;
        isElectionActive = false;
    }

    // A payable function for general donations
    function donate() public payable {
        require(msg.value > 0, "Donation must be greater than 0");
        emit DonationReceived(msg.sender, msg.value);
    }

    // The owner can withdraw all the Ether from the contract
    function withdrawDonations() public onlyOwner {
        uint balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        owner.transfer(balance);
        emit FundsWithdrawn(balance);
    }

    function startElection() public onlyOwner {
        isElectionActive = true;
        emit ElectionStarted();
    }

    function endElection() public onlyOwner {
        isElectionActive = false;
        emit ElectionEnded();
    }

    // A payable function to cast a vote with a small fee
    function voteAndPay(string memory name) public payable electionOngoing {
        require(validCandidate(name), "Candidate not valid");
        require(!hasVoted[msg.sender], "You have already voted");
        require(msg.value >= 0.001 ether, "You must pay a voting fee of 0.001 ETH");

        votesReceived[name] += 1;
        hasVoted[msg.sender] = true;

        emit VoteCasted(msg.sender, name);
    }

    function totalVotesFor(string memory name) public view returns (uint) {
        require(validCandidate(name), "Candidate not valid");
        return votesReceived[name];
    }

    function validCandidate(string memory name) public view returns (bool) {
        for (uint i = 0; i < candidateList.length; i++) {
            if (keccak256(bytes(candidateList[i])) == keccak256(bytes(name))) {
                return true;
            }
        }
        return false;
    }

    function getAllVotes() public view returns (string[] memory, uint[] memory) {
        uint[] memory voteCounts = new uint[](candidateList.length);
        for (uint i = 0; i < candidateList.length; i++) {
            voteCounts[i] = votesReceived[candidateList[i]];
        }
        return (candidateList, voteCounts);
    }

    function addCandidate(string memory name) public onlyOwner {
        require(!validCandidate(name), "Candidate already exists");
        candidateList.push(name);
        emit CandidateAdded(name);
    }
}

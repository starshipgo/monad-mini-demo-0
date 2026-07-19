// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract DailyCheckIn {
    mapping(address => uint256) public checkInCount;
    mapping(address => uint256) public lastCheckInTime;

    event CheckedIn(address indexed user, uint256 timestamp, uint256 totalCount);

    function checkIn() external {
        require(
            block.timestamp >= lastCheckInTime[msg.sender] + 1 days,
            "Already checked in"
        );

        lastCheckInTime[msg.sender] = block.timestamp;
        checkInCount[msg.sender] += 1;

        emit CheckedIn(msg.sender, block.timestamp, checkInCount[msg.sender]);
    }

    function canCheckIn(address user) external view returns (bool) {
        return block.timestamp >= lastCheckInTime[user] + 1 days;
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title DailyCheckIn
/// @notice Each wallet can check in once per UTC calendar day.
contract DailyCheckIn {
    /// @notice Number of successful check-ins completed by each wallet.
    mapping(address => uint256) public checkInCount;

    /// @notice Last UTC day number on which each wallet checked in.
    /// @dev The day number is block.timestamp divided by 1 day.
    mapping(address => uint256) public lastCheckInDay;

    event CheckedIn(
        address indexed user,
        uint256 indexed day,
        uint256 totalCount
    );

    /// @notice Check in for the current UTC calendar day.
    function checkIn() external {
        uint256 currentDay = block.timestamp / 1 days;

        require(
            lastCheckInDay[msg.sender] != currentDay,
            "Already checked in today"
        );

        lastCheckInDay[msg.sender] = currentDay;
        checkInCount[msg.sender] += 1;

        emit CheckedIn(msg.sender, currentDay, checkInCount[msg.sender]);
    }

    /// @notice Returns whether a wallet can check in during the current UTC day.
    function canCheckIn(address user) external view returns (bool) {
        uint256 currentDay = block.timestamp / 1 days;
        return lastCheckInDay[user] != currentDay;
    }
}

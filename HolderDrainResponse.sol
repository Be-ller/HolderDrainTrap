// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DrainAlertResponder {
    event DrainAlert(
        address indexed token,
        address indexed holder,
        uint256 baseline,
        uint256 current,
        uint256 drop,
        uint256 blockNumber,
        address reporter
    );

    // Matches the payload encoded by the trap:
    // respondWithDrainAlert(address token, address holder, uint256 baseline, uint256 current, uint256 drop, uint256 blockNumber)
    function respondWithDrainAlert(
        address token,
        address holder,
        uint256 baseline,
        uint256 current,
        uint256 drop,
        uint256 blockNumber
    ) external {
        emit DrainAlert(token, holder, baseline, current, drop, blockNumber, msg.sender);
    }
}

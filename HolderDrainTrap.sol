// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// Minimal ITrap interface
interface ITrap {
    function collect() external view returns (bytes memory);
    function shouldRespond(bytes[] calldata collectOutputs) external pure returns (bool, bytes memory);
}

/// Minimal ERC20 interface for balanceOf
interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
}

/// HolderDrainTrap (embedded config)
contract Trap is ITrap {
    // === CONFIGURATION ===
    // Monitored ERC20 token (checksummed literal)
    address public constant TOKEN = 0xe7F67af604A794ae12401319d76A63E855DCf569;

    // Holder to monitor (checksummed literal)
    address public constant HOLDER = 0xb6848fb3F4D427fA36D155Be8a0132f0B6422411;

    // Known starting balance: 10,000,000 tokens (18 decimals)
    uint256 public constant BASELINE = 10_000_000 * (10 ** 18);

    // Alert threshold: trigger if balance drops below 8,000,000 tokens
    uint256 public constant ALERT_THRESHOLD = 8_000_000 * (10 ** 18);

    // === LOGIC ===
    /// collect() returns the current holder balance and the block number
    function collect() external view override returns (bytes memory) {
        uint256 bal = IERC20(TOKEN).balanceOf(HOLDER);
        return abi.encode(bal, block.number);
    }

    /// shouldRespond() is pure: it inspects the collectOutputs supplied by operators.
    /// Triggers when latest balance < ALERT_THRESHOLD
    function shouldRespond(bytes[] calldata collectOutputs)
        external
        pure
        override
        returns (bool, bytes memory)
    {
        if (collectOutputs.length == 0) {
            return (false, "");
        }

        // decode latest sample (assume collectOutputs[0] is the most recent)
        (uint256 latestBalance, uint256 latestBlock) = abi.decode(collectOutputs[0], (uint256, uint256));

        if (latestBalance < ALERT_THRESHOLD) {
            // compute drop relative to baseline for reporting
            uint256 dropFromBaseline = 0;
            if (BASELINE > latestBalance) {
                dropFromBaseline = BASELINE - latestBalance;
            }

            // Payload for responder:
            // (token, holder, baseline, current, dropFromBaseline, latestBlock)
            bytes memory payload = abi.encode(TOKEN, HOLDER, BASELINE, latestBalance, dropFromBaseline, latestBlock);
            return (true, payload);
        }

        return (false, "");
    }
}

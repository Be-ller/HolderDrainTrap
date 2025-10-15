HolderDrainTrap
A simple balance-drop monitoring PoC trap for Drosera Network
🪴 Overview

HolderDrainTrap is a minimalistic Proof-of-Concept (PoC) Drosera trap designed to monitor a specific ERC-20 token balance and automatically respond if that balance drops below a defined threshold.

This trap demonstrates how Drosera’s monitoring logic can be used for automated balance surveillance—for example, alerting a DAO, operator, or protocol if a key wallet loses a critical amount of tokens.

The contract follows Drosera’s required structure with:

✅ collect() — gathers on-chain state data

✅ shouldRespond() — pure logic determining if response is needed

✅ A paired responder contract for emitting alerts

✅ No constructor arguments or mutable configuration

⚙️ Trap Configuration
Parameter	Value
Token	0xe7F67af604A794ae12401319d76A63E855DCf569
Monitored Holder	0xb6848fb3F4D427fA36D155Be8a0132f0B6422411
Baseline Balance	10,000,000 tokens
Alert Threshold	Triggers when balance < 8,000,000 tokens
Decimals	18
Network	Hoodi Testnet (Chain ID: 560048)
🧩 Core Logic

The trap continuously reads the token balance of the specified holder.
If the balance ever drops below 8,000,000 tokens, it triggers a response through the DrainAlertResponder contract.

Key Components
collect()

Fetches the current token balance and the current block number.

function collect() external view override returns (bytes memory);

shouldRespond()

Stateless, pure function that determines if the response condition is met.

function shouldRespond(bytes[] calldata collectOutputs)
    external
    pure
    override
    returns (bool, bytes memory);


If triggered, it encodes:

(token, holder, baseline, currentBalance, dropFromBaseline, blockNumber)

Response Function

The responder contract receives that payload and emits an on-chain DrainAlert event.

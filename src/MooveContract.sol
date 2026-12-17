// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";

contract MooveContract is ERC721, VRFConsumerBaseV2Plus {
    uint256 public immutable subscriptionId;
    bytes32 public immutable gasLane;
    uint256 public immutable maxWaitSeconds;
    uint16 public immutable maxSupply;
    address public immutable permitSigner;

    error ConstructorValuesCannotBeZero(address _permitSigner, uint16 _maxSupply, uint256 _maxWaitSeconds);
    error GasLaneCannotBeZero();
    error SubscriptionIdCannotBeZero();

    constructor(
        address _coordinator,
        uint256 _subscriptionId,
        bytes32 _gasLane,
        uint256 _maxWaitSeconds,
        uint16 _maxSupply,
        address _permitSigner
    ) VRFConsumerBaseV2Plus(_coordinator) ERC721("Moove", "MOOV") {

        if (_permitSigner == address(0) || _maxSupply == 0 || _maxWaitSeconds == 0) {
            revert ConstructorValuesCannotBeZero(_permitSigner, _maxSupply, _maxWaitSeconds);
        }
        if (_gasLane == bytes32(0)) {
            revert GasLaneCannotBeZero();
        }
        if (_subscriptionId == 0) {
            revert SubscriptionIdCannotBeZero();
        }

        subscriptionId = _subscriptionId;
        gasLane = _gasLane;
        maxWaitSeconds = _maxWaitSeconds;
        maxSupply = _maxSupply;
        permitSigner = _permitSigner;
    }

    function fulfillRandomWords(uint256 requestId, uint256[] calldata randomWords) internal override {}
}

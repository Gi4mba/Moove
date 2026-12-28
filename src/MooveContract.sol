// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import {Cities, MeansOfTransport, TokenTraits} from "./MooveTypes.sol";

contract MooveContract is ERC721, VRFConsumerBaseV2Plus {
    uint256 public immutable subscriptionId;
    bytes32 public immutable gasLane;
    uint256 public immutable maxWaitSeconds;
    uint16 public immutable maxSupply;
    address public immutable permitSigner;
    uint256 public tokenId;
    string public baseIPFS;

    mapping(uint256 id => TokenTraits) public traitsOf;
    mapping(uint256 rideId => bool) public isRideAlreadyUsed;

    error ConstructorValuesCannotBeZero(
        address _permitSigner, uint16 _maxSupply, uint256 _maxWaitSeconds, string _baseIPFS
    );
    error GasLaneCannotBeZero();
    error SubscriptionIdCannotBeZero();
    error InvalidPermit();
    error RideAlreadyUsed();

    constructor(
        address _coordinator,
        uint256 _subscriptionId,
        bytes32 _gasLane,
        uint256 _maxWaitSeconds,
        uint16 _maxSupply,
        address _permitSigner,
        string memory _baseIPFS
    ) VRFConsumerBaseV2Plus(_coordinator) ERC721("Moove", "MOOV") {
        if (_permitSigner == address(0) || _maxSupply == 0 || _maxWaitSeconds == 0 || bytes(_baseIPFS).length == 0) {
            revert ConstructorValuesCannotBeZero(_permitSigner, _maxSupply, _maxWaitSeconds, _baseIPFS);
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
        baseIPFS = _baseIPFS;
    }

    function fulfillRandomWords(uint256 requestId, uint256[] calldata randomWords) internal override {}

    function _createNFTToken(address to, Cities city, MeansOfTransport vehicle) internal returns (uint256) {
        tokenId++;
        traitsOf[tokenId] = TokenTraits(city, vehicle);

        _safeMint(to, tokenId);

        return tokenId;
    }

    function _meansOfTransportName(MeansOfTransport vehicle) internal pure returns (string memory) {
        string[3] memory names = ["bicycle", "car", "scooter"];
        return names[uint256(vehicle)];
    }

    function _citiesName(Cities city) internal pure returns (string memory) {
        string[10] memory names =
            ["amsterdam", "berlin", "lisbon", "london", "madrid", "paris", "rome", "tokyo", "vienna", "washington"];
        return names[uint256(city)];
    }

    function tokenURI(uint256 id) public view override returns (string memory) {
        _requireOwned(id);
        TokenTraits memory tokenTraits = traitsOf[id];
        string memory cityName = _citiesName(tokenTraits.city);
        string memory meansOfTransportName = _meansOfTransportName(tokenTraits.vehicle);

        return string.concat(baseIPFS, cityName, "-", meansOfTransportName, ".json");
    }

    function _consumePermit(uint8 v, bytes32 r, bytes32 s, uint256 rideId) internal {
        if (isRideAlreadyUsed[rideId]) {
            revert RideAlreadyUsed();
        }

        bytes32 digest = keccak256(abi.encode(msg.sender, rideId, block.chainid, address(this)));
        address signer = ecrecover(digest, v, r, s);

        if (signer != permitSigner) {
            revert InvalidPermit();
        }

        isRideAlreadyUsed[rideId] = true;
    }
}

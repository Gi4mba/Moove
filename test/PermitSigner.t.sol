// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

import {Test} from "forge-std/Test.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {MooveContract} from "../src/MooveContract.sol";

contract MooveContractHarness is MooveContract {
    constructor(
        address _mockCoordinator,
        uint256 _subscriptionId,
        bytes32 _gasLane,
        uint256 _maxWaitSeconds,
        uint16 _maxSupply,
        address _permitSigner,
        string memory _baseIPFS
    )
        MooveContract(
            _mockCoordinator, _subscriptionId, _gasLane, _maxWaitSeconds, _maxSupply, _permitSigner, _baseIPFS
        )
    {}

    function consumePermit(uint8 v, bytes32 r, bytes32 s, uint256 rideId) public {
        _consumePermit(v, r, s, rideId);
    }
}

contract TestMooveContract is Test {
    VRFCoordinatorV2_5Mock mockCoordinator;
    address permitSigner;
    bytes32 gasLane;
    MooveContractHarness mooveContract;
    MooveContractHarness mooveContract2;
    address alice;
    address bob;
    uint256 permitSignerPK;
    uint256 bobPK;

    function setUp() public {
        mockCoordinator = new VRFCoordinatorV2_5Mock(0.05 ether, 1e9, 4e15);

        (permitSigner, permitSignerPK) = makeAddrAndKey("permitSigner");
        (bob, bobPK) = makeAddrAndKey("Bob");
        gasLane = keccak256("maxGasToleranceAllowed"); // bytes32

        mooveContract = new MooveContractHarness(
            address(mockCoordinator), 15468790, gasLane, 120, 300, permitSigner, "ipfs://qualcosa/"
        );

        alice = makeAddr("Alice");
    }

    function test_ConsumePermit_ValidPermit_MarksRideAsUsed() public {
        uint256 rideId = 487761;

        bytes32 digest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(permitSignerPK, digest);

        bool wasUsedBeforeCall = mooveContract.isRideAlreadyUsed(rideId);
        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, rideId);
        bool wasUsedAfterCall = mooveContract.isRideAlreadyUsed(rideId);

        assertFalse(wasUsedBeforeCall);
        assertTrue(wasUsedAfterCall);
    }

    function test_ConsumePermit_RevertsOnInvalidPermitSignerPK() public {
        uint256 rideId = 230564;

        bytes32 digest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(bobPK, digest);

        bool wasUsedBeforeCall = mooveContract.isRideAlreadyUsed(rideId);
        vm.expectRevert(MooveContract.InvalidPermit.selector);
        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, rideId);
        bool wasUsedAfterCall = mooveContract.isRideAlreadyUsed(rideId);

        assertFalse(wasUsedBeforeCall);
        assertFalse(wasUsedAfterCall);
    }

    function test_ConsumePermit_RevertsOnDifferentRideId() public {
        uint256 rideId = 154866;
        uint256 differentRideId = 140299;

        bytes32 digest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(permitSignerPK, digest);

        bool wasUsedBeforeCall = mooveContract.isRideAlreadyUsed(differentRideId);
        vm.expectRevert(MooveContract.InvalidPermit.selector);
        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, differentRideId);
        bool wasUsedAfterCall = mooveContract.isRideAlreadyUsed(differentRideId);

        assertFalse(wasUsedBeforeCall);
        assertFalse(wasUsedAfterCall);
    }

    function test_ConsumePermit_RevertsOnDifferentCaller() public {
        uint256 rideId = 123;

        bytes32 digest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(permitSignerPK, digest);

        bool wasUsedBeforeCall = mooveContract.isRideAlreadyUsed(rideId);
        vm.expectRevert(MooveContract.InvalidPermit.selector);
        vm.prank(bob);
        mooveContract.consumePermit(v, r, s, rideId);
        bool wasUsedAfterCall = mooveContract.isRideAlreadyUsed(rideId);

        assertFalse(wasUsedBeforeCall);
        assertFalse(wasUsedAfterCall);
    }

    function test_ConsumePermit_RevertsOnRideAlreadyUsed() public {
        uint256 rideId = 7100256;

        bytes32 firstDigest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(permitSignerPK, firstDigest);

        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, rideId);

        bytes32 secondDigest = keccak256(abi.encode(bob, rideId, block.chainid, address(mooveContract)));
        (v, r, s) = vm.sign(permitSignerPK, secondDigest);

        vm.expectRevert(MooveContract.RideAlreadyUsed.selector);
        vm.prank(bob);
        mooveContract.consumePermit(v, r, s, rideId);
    }

    function test_ConsumePermit_ValidPermit_OnDifferentRides() public {
        uint256 rideId = 10;

        bytes32 firstDigest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(permitSignerPK, firstDigest);

        bool wasUsedBeforeFirstCall = mooveContract.isRideAlreadyUsed(rideId);
        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, rideId);
        bool wasUsedAfterFirstCall = mooveContract.isRideAlreadyUsed(rideId);

        rideId = 9;

        bytes32 secondDigest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (v, r, s) = vm.sign(permitSignerPK, secondDigest);

        bool wasUsedBeforeSecondCall = mooveContract.isRideAlreadyUsed(rideId);
        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, rideId);
        bool wasUsedAfterSecondCall = mooveContract.isRideAlreadyUsed(rideId);

        assertFalse(wasUsedBeforeFirstCall);
        assertFalse(wasUsedBeforeSecondCall);
        assertTrue(wasUsedAfterFirstCall);
        assertTrue(wasUsedAfterSecondCall);
    }

    function test_ConsumePermit_RevertsOnDifferentContract() public {
        mooveContract2 = new MooveContractHarness(
            address(mockCoordinator), 15468790, gasLane, 120, 300, permitSigner, "ipfs://qualcosa/"
        );

        uint256 rideId = 1;

        bytes32 firstDigest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(permitSignerPK, firstDigest);
        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, rideId);

        vm.expectRevert(MooveContract.InvalidPermit.selector);
        vm.prank(alice);
        mooveContract2.consumePermit(v, r, s, rideId);
    }

    function test_ConsumePermit_RevertsOnDifferentChainid() public {
        uint256 rideId = 1;

        bytes32 firstDigest = keccak256(abi.encode(alice, rideId, block.chainid, address(mooveContract)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(permitSignerPK, firstDigest);

        vm.chainId(123);
        vm.expectRevert(MooveContract.InvalidPermit.selector);
        vm.prank(alice);
        mooveContract.consumePermit(v, r, s, rideId);
    }
}

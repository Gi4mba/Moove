// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

import {Test} from "forge-std/Test.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {MooveContract} from "../src/MooveContract.sol";
import {Cities, MeansOfTransport} from "../src/MooveTypes.sol";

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

    function createNFTToken(address to, Cities city, MeansOfTransport vehicle) public returns (uint256) {
        uint256 id = _createNFTToken(to, city, vehicle);
        return id;
    }
}

contract TestMooveContract is Test {
    VRFCoordinatorV2_5Mock mockCoordinator;
    address permitSigner;
    bytes32 gasLane;
    MooveContractHarness mooveContract;
    address alice;
    address bob;

    function setUp() public {
        mockCoordinator = new VRFCoordinatorV2_5Mock(0.05 ether, 1e9, 4e15);

        // Variable creation for Moove Contract constructor
        permitSigner = makeAddr("permitSigner"); // address
        gasLane = keccak256("maxGasToleranceAllowed"); // bytes32

        mooveContract = new MooveContractHarness(
            address(mockCoordinator), 15468790, gasLane, 120, 300, permitSigner, "ipfs://qualcosa/"
        );

        alice = makeAddr("Alice");
        bob = makeAddr("Bob");
    }

    function test_MooveContract_TokenNameAndSymolEqualsConstructor() public view {
        string memory contractName = mooveContract.name();
        string memory contractSymbol = mooveContract.symbol();

        assertEq(contractName, "Moove");
        assertEq(contractSymbol, "MOOV");
    }

    function test_CreateNFTToken_AssignsFirstIdToRecipient() public {
        Cities city = Cities.London;
        MeansOfTransport vehicle = MeansOfTransport.Car;

        uint256 id = mooveContract.createNFTToken(alice, city, vehicle);

        assertEq(id, 1);
        assertEq(mooveContract.ownerOf(id), alice);
    }

    function test_CreateNFTToken_TokenURIMatchesJsonFile() public {
        Cities city = Cities.London;
        MeansOfTransport vehicle = MeansOfTransport.Car;

        uint256 id = mooveContract.createNFTToken(alice, city, vehicle);
        string memory tokenURI = mooveContract.tokenURI(id);

        assertEq(tokenURI, "ipfs://qualcosa/london-car.json");
    }

    function test_CreateNFTToken_TokenURIUnchangedAfterTransfer() public {
        Cities city = Cities.Amsterdam;
        MeansOfTransport vehicle = MeansOfTransport.Scooter;
        uint256 id = mooveContract.createNFTToken(alice, city, vehicle);

        vm.prank(alice);
        mooveContract.safeTransferFrom(alice, bob, id);
        string memory tokenURI = mooveContract.tokenURI(id);

        assertEq(mooveContract.ownerOf(id), bob);
        assertEq(tokenURI, "ipfs://qualcosa/amsterdam-scooter.json");
    }
}

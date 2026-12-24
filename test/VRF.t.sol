// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

import {Test} from "forge-std/Test.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";

// CONSUMER CONTRACT
// It passes coordinator address to the base, asks and receives random words
contract TestConsumer is VRFConsumerBaseV2Plus {
    uint256 subscriptionId;
    mapping(uint256 requestId => bool) public isRequested;
    mapping(uint256 requestId => uint256) public randomWordOf;

    error UnknownRequest();

    constructor(address coordinator, uint256 _subscriptionId) VRFConsumerBaseV2Plus(coordinator) {
        subscriptionId = _subscriptionId;
    }

    function fulfillRandomWords(uint256 requestId, uint256[] calldata randomWords) internal override {
        if (!isRequested[requestId]) {
            revert UnknownRequest();
        }
        randomWordOf[requestId] = randomWords[0];
    }

    function sendRequest() public returns (uint256) {
        // Request "form" preparation
        VRFV2PlusClient.RandomWordsRequest memory req = VRFV2PlusClient.RandomWordsRequest({
            keyHash: bytes32(0),
            subId: subscriptionId,
            requestConfirmations: 3,
            callbackGasLimit: 100000,
            numWords: 1,
            // Nested form for extra args: force native payment only
            extraArgs: VRFV2PlusClient._argsToBytes(VRFV2PlusClient.ExtraArgsV1({nativePayment: true}))
        });

        uint256 requestId = s_vrfCoordinator.requestRandomWords(req);
        isRequested[requestId] = true;

        return requestId;
    }
}

contract VRFTest is Test {
    VRFCoordinatorV2_5Mock mockCoordinator;
    TestConsumer consumer;
    uint256 subscriptionId;

    function setUp() public {
        mockCoordinator = new VRFCoordinatorV2_5Mock(0.05 ether, 1e9, 4e15);
        // Base Cost .05 ETH, Gas Price 1 gwei, Conversion Ratio 4e15 wei per LINK

        subscriptionId = mockCoordinator.createSubscription();
        mockCoordinator.fundSubscriptionWithNative{value: 1 ether}(subscriptionId);

        // Creates a consumer and adds it to authorized addresses list
        consumer = new TestConsumer(address(mockCoordinator), subscriptionId);
        mockCoordinator.addConsumer(subscriptionId, address(consumer));
    }

    function test_Subscription_NativeBalanceEqualsFundedAmount() public view {
        (, uint96 nativeBalance,,,) = mockCoordinator.getSubscription(subscriptionId);
        assertEq(nativeBalance, 1 ether);
    }

    function test_Subscription_HasOnlyTestConsumer() public view {
        (,,,, address[] memory consumerList) = mockCoordinator.getSubscription(subscriptionId);

        assertEq(consumerList.length, 1);
        assertEq(consumerList[0], address(consumer));
    }

    function test_RequestRandomWord_MarksIdAsRequested() public {
        uint256 requestId = consumer.sendRequest();
        assertTrue(consumer.isRequested(requestId));
    }

    function test_Fulfill_StoresRandomWordForRequest() public {
        uint256 requestId = consumer.sendRequest();

        uint256[] memory words = new uint256[](1);
        words[0] = 42;

        mockCoordinator.fulfillRandomWordsWithOverride(requestId, address(consumer), words);

        assertEq(consumer.randomWordOf(requestId), 42);
    }

    function test_Fulfill_RevertsOnUnknownRequest() public {
        uint256[] memory words = new uint256[](1);

        vm.expectRevert(TestConsumer.UnknownRequest.selector);
        vm.prank(address(mockCoordinator));

        consumer.rawFulfillRandomWords(999, words);
    }

    function test_Fulfill_RevertsOnCallerOtherThanCoordinator() public {
        uint256 requestId = consumer.sendRequest();

        uint256[] memory words = new uint256[](1);
        vm.expectPartialRevert(VRFConsumerBaseV2Plus.OnlyCoordinatorCanFulfill.selector);

        consumer.rawFulfillRandomWords(requestId, words);
    }
}

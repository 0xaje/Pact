// SPDX-License-Identifier: MIT
pragma solidity 0.8.29;

import {
    PactOrganizationRegistry
} from "../../src/core/PactOrganizationRegistry.sol";
import {PactTreasury} from "../../src/core/PactTreasury.sol";
import {
    IPactOrganizationRegistry
} from "../../src/interfaces/IPactOrganizationRegistry.sol";
import {SafeERC20Minimal} from "../../src/interfaces/IERC20Minimal.sol";
import {TestUSDCFixture} from "../fixtures/TestUSDCFixture.sol";

interface VmTreasury {
    function chainId(uint256) external;
    function etch(address, bytes calldata) external;

    function prank(address) external;
    function deal(address, uint256) external;
    function expectRevert(bytes4) external;
    function expectRevert(bytes calldata) external;
}

contract DummyGatewayContract {
    function ping() external pure returns (bool) {
        return true;
    }
}

contract PactTreasuryCustodyTest {
    VmTreasury private constant vm =
        VmTreasury(
            address(uint160(uint256(keccak256("hevm cheat code"))))
        );

    address private constant PROTOCOL_ADMIN = address(0x1111);
    address private constant GATEWAY_1 = address(0x2222);
    address private constant GATEWAY_2 = address(0x3333);

    address private constant ADMIN_A = address(0xA001);
    address private constant MANAGER_A = address(0xA002);
    address private constant DEPOSITOR_A = address(0xA003);

    address private constant ADMIN_B = address(0xB001);
    address private constant MANAGER_B = address(0xB002);
    address private constant DEPOSITOR_B = address(0xB003);

    address private constant ATTACKER = address(0xDEAD);

    TestUSDCFixture private usdc;
    PactOrganizationRegistry private registry;
    PactTreasury private treasury;

    bytes32 private orgA;
    bytes32 private orgB;

    function setUp() public {
        usdc = new TestUSDCFixture();
        registry = new PactOrganizationRegistry();
        treasury = new PactTreasury(
            address(usdc),
            address(registry),
            PROTOCOL_ADMIN
        );

        orgA = registry.createOrganization("Org Alpha", ADMIN_A);
        orgB = registry.createOrganization("Org Beta", ADMIN_B);

        vm.prank(ADMIN_A);
        registry.grantRole(
            orgA,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );

        vm.prank(ADMIN_B);
        registry.grantRole(
            orgB,
            MANAGER_B,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
    }

    function testConstructorRejectsZeroAddresses() public {
        vm.expectRevert(PactTreasury.InvalidAddress.selector);
        new PactTreasury(address(0), address(registry), PROTOCOL_ADMIN);

        vm.expectRevert(PactTreasury.InvalidAddress.selector);
        new PactTreasury(address(usdc), address(0), PROTOCOL_ADMIN);

        vm.expectRevert(PactTreasury.InvalidAddress.selector);
        new PactTreasury(address(usdc), address(registry), address(0));
    }

    function testReactiveGatewayOneTimeConfigurationByProtocolAdmin() public {
        DummyGatewayContract gw1 = new DummyGatewayContract();
        DummyGatewayContract gw2 = new DummyGatewayContract();

        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedProtocolAdmin.selector,
                ADMIN_A
            )
        );
        treasury.setReactiveGateway(address(gw1));

        vm.prank(PROTOCOL_ADMIN);
        vm.expectRevert(PactTreasury.InvalidAddress.selector);
        treasury.setReactiveGateway(address(0));

        // EOA without deployed code must be rejected
        vm.prank(PROTOCOL_ADMIN);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.GatewayMustBeContract.selector,
                GATEWAY_1
            )
        );
        treasury.setReactiveGateway(GATEWAY_1);

        vm.prank(PROTOCOL_ADMIN);
        treasury.setReactiveGateway(address(gw1));
        assert(treasury.reactiveGateway() == address(gw1));
        assert(
            treasury.BASE_SEPOLIA_USDC() ==
                0x036CbD53842c5426634e7929541eC2318f3dCF7e
        );

        // Cannot replace once configured
        vm.prank(PROTOCOL_ADMIN);
        vm.expectRevert(PactTreasury.GatewayAlreadyConfigured.selector);
        treasury.setReactiveGateway(address(gw2));
    }

    function testDepositAndAuthoritativeAccounting() public {
        uint256 amountA = 100_000_000; // 100 USDC
        uint256 amountB = 250_000_000; // 250 USDC

        usdc.mint(DEPOSITOR_A, amountA);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), amountA);
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, amountA);

        usdc.mint(DEPOSITOR_B, amountB);
        vm.prank(DEPOSITOR_B);
        usdc.approve(address(treasury), amountB);
        vm.prank(DEPOSITOR_B);
        treasury.deposit(orgB, amountB);

        (
            uint256 balA,
            uint256 resA,
            uint256 availA,
            uint256 paidA,
            uint256 relA
        ) = treasury.getOrgAccounting(orgA);
        assert(balA == amountA);
        assert(resA == 0);
        assert(availA == amountA);
        assert(paidA == 0);
        assert(relA == 0);

        (uint256 balB, , uint256 availB, , ) = treasury.getOrgAccounting(orgB);
        assert(balB == amountB);
        assert(availB == amountB);

        assert(treasury.globalBalance() == amountA + amountB);
        assert(treasury.globalReserved() == 0);
        assert(treasury.actualUsdcCustody() == amountA + amountB);
        assert(treasury.unallocatedUsdcCustody() == 0);
    }

    function testRejectInvalidDeposits() public {
        // Zero amount
        vm.prank(DEPOSITOR_A);
        vm.expectRevert(PactTreasury.InvalidAmount.selector);
        treasury.deposit(orgA, 0);

        // Unknown org
        bytes32 fakeOrg = keccak256("nonexistent");
        vm.prank(DEPOSITOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.OrganizationNotActive.selector,
                fakeOrg
            )
        );
        treasury.deposit(fakeOrg, 1_000_000);

        // Fee-on-transfer mismatch
        usdc.mint(DEPOSITOR_A, 10_000_000);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), 10_000_000);
        usdc.setFeeOnTransferAmount(100);
        vm.prank(DEPOSITOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.DepositAmountMismatch.selector,
                10_000_000,
                9_999_900
            )
        );
        treasury.deposit(orgA, 10_000_000);
        usdc.setFeeOnTransferAmount(0);

        // Failing transferFrom
        usdc.setForceFailTransferFrom(true);
        vm.prank(DEPOSITOR_A);
        vm.expectRevert(SafeERC20Minimal.ERC20TransferFromFailed.selector);
        treasury.deposit(orgA, 10_000_000);
    }

    function testUnsolicitedTransferCannotBeSpentByOrganizations() public {
        uint256 depositA = 100_000_000;
        uint256 unsolicited = 500_000_000;

        usdc.mint(DEPOSITOR_A, depositA);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), depositA);
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, depositA);

        // Direct ERC-20 transfer bypassing deposit()
        usdc.mint(ATTACKER, unsolicited);
        vm.prank(ATTACKER);
        usdc.transfer(address(treasury), unsolicited);

        assert(treasury.actualUsdcCustody() == depositA + unsolicited);
        assert(treasury.globalBalance() == depositA);
        assert(treasury.unallocatedUsdcCustody() == unsolicited);
        assert(treasury.availableFunds(orgA) == depositA);
        assert(treasury.availableFunds(orgB) == 0);

        // Org A cannot withdraw more than its credited depositA
        vm.prank(MANAGER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.InsufficientAvailableFunds.selector,
                depositA + 1,
                depositA
            )
        );
        treasury.withdrawAvailable(orgA, MANAGER_A, depositA + 1);
    }

    function testWithdrawAvailableAuthorizationAndIsolation() public {
        uint256 depositA = 100_000_000;
        usdc.mint(DEPOSITOR_A, depositA);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), depositA);
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, depositA);

        // Org B manager cannot withdraw Org A funds
        vm.prank(MANAGER_B);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedRole.selector,
                orgA,
                MANAGER_B,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        );
        treasury.withdrawAvailable(orgA, MANAGER_B, 10_000_000);

        // Org A admin without TREASURY_MANAGER role cannot withdraw
        vm.prank(ADMIN_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedRole.selector,
                orgA,
                ADMIN_A,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        );
        treasury.withdrawAvailable(orgA, ADMIN_A, 10_000_000);

        // Authorized withdrawal succeeds
        vm.prank(MANAGER_A);
        treasury.withdrawAvailable(orgA, MANAGER_A, 40_000_000);
        assert(usdc.balanceOf(MANAGER_A) == 40_000_000);
        assert(treasury.availableFunds(orgA) == 60_000_000);
        assert(treasury.globalBalance() == 60_000_000);
    }

    function testTreasuryRejectsNativeEthTransfers() public {
        vm.deal(ATTACKER, 1 ether);
        vm.prank(ATTACKER);
        (bool ok, ) = address(treasury).call{value: 0.1 ether}("");
        assert(!ok);
    }

    function testReentrancyBlockedOnDepositAndWithdraw() public {
        usdc.mint(DEPOSITOR_A, 100_000_000);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), 100_000_000);

        // Attempt reentrant deposit during transferFrom
        usdc.setReenterHook(
            address(treasury),
            abi.encodeWithSelector(
                treasury.deposit.selector,
                orgA,
                10_000_000
            )
        );
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, 50_000_000);

        // Inner reentrant call must have failed with ReentrancyGuardReentrantCall
        assert(!usdc.lastReenterSuccess());
        assert(
            keccak256(usdc.lastReenterReturnData()) ==
                keccak256(
                    abi.encodeWithSelector(
                        PactTreasury.ReentrancyGuardReentrantCall.selector
                    )
                )
        );
        // Only the outer 50_000_000 deposit succeeded
        assert(treasury.availableFunds(orgA) == 50_000_000);
        assert(treasury.globalBalance() == 50_000_000);
    }

    function testWithdrawalReentrancyBlocked() public {
        usdc.mint(DEPOSITOR_A, 100_000_000);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), 100_000_000);
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, 100_000_000);

        usdc.setReenterHook(
            address(treasury),
            abi.encodeWithSelector(
                treasury.withdrawAvailable.selector,
                orgA,
                MANAGER_A,
                10_000_000
            )
        );

        vm.prank(MANAGER_A);
        treasury.withdrawAvailable(orgA, MANAGER_A, 25_000_000);

        assert(!usdc.lastReenterSuccess());
        assert(
            keccak256(usdc.lastReenterReturnData()) ==
                keccak256(
                    abi.encodeWithSelector(
                        PactTreasury.ReentrancyGuardReentrantCall.selector
                    )
                )
        );
        assert(treasury.availableFunds(orgA) == 75_000_000);
        assert(treasury.globalBalance() == 75_000_000);
    }

    function testRejectOutgoingTransferMismatchAndFailedWithdrawal() public {
        usdc.mint(DEPOSITOR_A, 100_000_000);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), 100_000_000);
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, 100_000_000);

        // Outgoing balance-delta mismatch
        usdc.setOutgoingFeeAmount(500);
        vm.prank(MANAGER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.TransferAmountMismatch.selector,
                20_000_000,
                20_000_000,
                19_999_500
            )
        );
        treasury.withdrawAvailable(orgA, MANAGER_A, 20_000_000);
        usdc.setOutgoingFeeAmount(0);
        assert(treasury.availableFunds(orgA) == 100_000_000);
        assert(treasury.globalBalance() == 100_000_000);

        // Failed transfer preserves accounting
        usdc.setForceFailTransfer(true);
        vm.prank(MANAGER_A);
        vm.expectRevert(SafeERC20Minimal.ERC20TransferFailed.selector);
        treasury.withdrawAvailable(orgA, MANAGER_A, 20_000_000);
        usdc.setForceFailTransfer(false);
        assert(treasury.availableFunds(orgA) == 100_000_000);
        assert(treasury.globalBalance() == 100_000_000);
    }

    function testInactiveOrgInsufficientAllowanceBalanceRevokedManagerAndInvalidWithdraw()
        public
    {
        // Insufficient allowance
        usdc.mint(DEPOSITOR_A, 50_000_000);
        vm.prank(DEPOSITOR_A);
        vm.expectRevert(SafeERC20Minimal.ERC20TransferFromFailed.selector);
        treasury.deposit(orgA, 50_000_000);

        // Insufficient token balance
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), 100_000_000);
        vm.prank(DEPOSITOR_A);
        vm.expectRevert(SafeERC20Minimal.ERC20TransferFromFailed.selector);
        treasury.deposit(orgA, 100_000_000);

        // Valid deposit of 50_000_000
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, 50_000_000);

        // Invalid withdrawal parameters
        vm.prank(MANAGER_A);
        vm.expectRevert(PactTreasury.InvalidAddress.selector);
        treasury.withdrawAvailable(orgA, address(0), 10_000_000);

        vm.prank(MANAGER_A);
        vm.expectRevert(PactTreasury.InvalidAmount.selector);
        treasury.withdrawAvailable(orgA, MANAGER_A, 0);

        // Revoked treasury manager
        vm.prank(ADMIN_A);
        registry.revokeRole(
            orgA,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        vm.prank(MANAGER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnauthorizedRole.selector,
                orgA,
                MANAGER_A,
                IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
            )
        );
        treasury.withdrawAvailable(orgA, MANAGER_A, 10_000_000);

        // Inactive organization blocks deposit and withdrawal
        vm.prank(ADMIN_A);
        registry.grantRole(
            orgA,
            MANAGER_A,
            IPactOrganizationRegistry.OrgRole.TREASURY_MANAGER
        );
        vm.prank(ADMIN_A);
        registry.setOrganizationActive(orgA, false);

        vm.prank(DEPOSITOR_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.OrganizationNotActive.selector,
                orgA
            )
        );
        treasury.deposit(orgA, 10_000_000);

        vm.prank(MANAGER_A);
        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.OrganizationNotActive.selector,
                orgA
            )
        );
        treasury.withdrawAvailable(orgA, MANAGER_A, 10_000_000);
    }

    function testFuzzMultiOrgAccountingIsolation(
        uint96 depA,
        uint96 depB,
        uint96 wdA
    ) public {
        if (depA == 0 || depB == 0) {
            return;
        }
        uint256 a = uint256(depA);
        uint256 b = uint256(depB);
        uint256 w = uint256(wdA) % a;

        usdc.mint(DEPOSITOR_A, a);
        vm.prank(DEPOSITOR_A);
        usdc.approve(address(treasury), a);
        vm.prank(DEPOSITOR_A);
        treasury.deposit(orgA, a);

        usdc.mint(DEPOSITOR_B, b);
        vm.prank(DEPOSITOR_B);
        usdc.approve(address(treasury), b);
        vm.prank(DEPOSITOR_B);
        treasury.deposit(orgB, b);

        if (w > 0) {
            vm.prank(MANAGER_A);
            treasury.withdrawAvailable(orgA, MANAGER_A, w);
        }

        assert(treasury.availableFunds(orgA) == a - w);
        assert(treasury.availableFunds(orgB) == b);
        assert(treasury.globalBalance() == (a - w) + b);
        assert(treasury.globalBalance() <= treasury.actualUsdcCustody());
    }

    function testRejectUnsupportedTreasuryChain() public {
        vm.chainId(11155111);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.UnsupportedTreasuryChain.selector,
                uint256(11155111)
            )
        );

        new PactTreasury(
            address(usdc), address(registry), PROTOCOL_ADMIN
        );
    }

    function testRejectIncorrectBaseSepoliaUsdc() public {
        vm.chainId(84532);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.IncorrectUsdcAddress.selector,
                address(usdc)
            )
        );

        new PactTreasury(
            address(usdc), address(registry), PROTOCOL_ADMIN
        );
    }

    function testRejectTokenWithoutBytecode() public {
        address invalidToken = address(0x9005);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.DependencyMustBeContract.selector,
                invalidToken
            )
        );

        new PactTreasury(
            invalidToken, address(registry), PROTOCOL_ADMIN
        );
    }

    function testRejectRegistryWithoutBytecode() public {
        address invalidRegistry = address(0x9006);

        vm.expectRevert(
            abi.encodeWithSelector(
                PactTreasury.DependencyMustBeContract.selector,
                invalidRegistry
            )
        );

        new PactTreasury(
            address(usdc), invalidRegistry, PROTOCOL_ADMIN
        );
    }

    function testAcceptConfiguredBaseSepoliaUsdcAddress() public {
        address approvedUsdc =
            0x036CbD53842c5426634e7929541eC2318f3dCF7e;

        // Local constructor test only, not live USDC evidence.
        vm.chainId(84532);
        vm.etch(approvedUsdc, address(usdc).code);

        PactTreasury configuredTreasury = new PactTreasury(
            approvedUsdc, address(registry), PROTOCOL_ADMIN
        );

        assert(address(configuredTreasury.usdc()) == approvedUsdc);
        assert(address(configuredTreasury.registry()) == address(registry));
    }

}

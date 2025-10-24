// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {eERC721, ERC721} from "../src/ERC721.sol";
import {oERC721, OptimizationERC721} from "../src/Optimization-ERC721.sol";

contract ERC721Test is Test {
    eERC721 eerc721;
    oERC721 oerc721;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        vm.startPrank(alice);
        eerc721 = new eERC721("ERC721", "ERC721");
        oerc721 = new oERC721("OERC721", "OERC721");

        oerc721.mint(alice, 1);
        eerc721.mint(alice, 1);
        vm.stopPrank();
    }

    function test_ERC721_supportsInterface() public {
        bool a = eerc721.supportsInterface(0x01ffc9a7);
        assertTrue(a);
    }

    function test_OptimizationERC721_supportsInterface() public {
        bool a = oerc721.supportsInterface(0x01ffc9a7);
        assertTrue(a);
    }

    function test_ERC721_ownerOf() public {
        eerc721.ownerOf(1);
    }

    function test_OptimizationERC721_ownerOf() public {
        oerc721.ownerOf(1);
    }

    function test_ERC721_balanceOf() public {
        eerc721.balanceOf(alice);
    }

    function test_OptimizationERC721_balanceOf() public {
        oerc721.balanceOf(alice);
    }

    function test_ERC721_setApprovalForAll() public {
        vm.startPrank(alice);
        eerc721.setApprovalForAll(bob, true);

        assertEq(eerc721.isApprovedForAll(alice, bob), true);
        vm.stopPrank();
    }

    function test_OptimizationERC721_setApprovalForAll() public {
        vm.startPrank(alice);
        oerc721.setApprovalForAll(bob, true);
        assertEq(oerc721.isApprovedForAll(alice, bob), true);
        vm.stopPrank();
    }

    function test_ERC721_Approval() public {
        vm.startPrank(alice);
        eerc721.approve(bob, 1);

        assertEq(eerc721._approvals(1), bob);
        assertEq(eerc721.ownerOf(1), alice);
        vm.stopPrank();
    }

    function test_OptimizationERC721_Approval() public {
        vm.startPrank(alice);
        oerc721.approve(bob, 1);

        assertEq(oerc721._approvals(1), bob);
        assertEq(oerc721.ownerOf(1), alice);
        vm.stopPrank();
    }

    function test_ERC721_getApproved() public {
        vm.startPrank(alice);
        eerc721.approve(bob, 1);

        address owner = eerc721.getApproved(1);

        assertEq(owner, bob);
        vm.stopPrank();
    }

    function test_OptimizationERC721_getApproved() public {
        vm.startPrank(alice);
        oerc721.approve(bob, 1);

        address owner = oerc721.getApproved(1);

        assertEq(owner, alice);
        vm.stopPrank();
    }

    function test_ERC721_transferFrom() public {
        vm.startPrank(alice);
        eerc721.transferFrom(alice, bob, 1);

        assertEq(eerc721.ownerOf(1), bob);
        assertEq(eerc721.balanceOf(bob), 1);
        assertEq(eerc721.balanceOf(alice), 0);
        vm.stopPrank();
    }

    function test_OptimizationERC721_transferFrom() public {
        vm.startPrank(alice);
        oerc721.transferFrom(alice, bob, 1);

        assertEq(oerc721.ownerOf(1), bob);
        assertEq(oerc721.balanceOf(bob), 1);
        assertEq(oerc721.balanceOf(alice), 0);
        vm.stopPrank();
    }

    function test_ERC721_safeTransferFrom() public {
        vm.startPrank(alice);
        eerc721.safeTransferFrom(alice, bob, 1);

        assertEq(eerc721.ownerOf(1), bob);
        assertEq(eerc721.balanceOf(bob), 1);
        assertEq(eerc721.balanceOf(alice), 0);
        vm.stopPrank();
    }

    function test_OptimizationERC721_safeTransferFrom() public {
        vm.startPrank(alice);
        oerc721.safeTransferFrom(alice, bob, 1);

        assertEq(oerc721.ownerOf(1), bob);
        assertEq(oerc721.balanceOf(bob), 1);
        assertEq(oerc721.balanceOf(alice), 0);
        vm.stopPrank();
    }

    function test_ERC721_safeTransferFromWithData() public {
        vm.startPrank(alice);
        eerc721.safeTransferFrom(alice, bob, 1, "data");

        assertEq(eerc721.ownerOf(1), bob);
        assertEq(eerc721.balanceOf(bob), 1);
        assertEq(eerc721.balanceOf(alice), 0);
        vm.stopPrank();
    }

    function test_OptimizationERC721_safeTransferFromWithData() public {
        vm.startPrank(alice);
        oerc721.safeTransferFrom(alice, bob, 1, "data");

        assertEq(oerc721.ownerOf(1), bob);
        assertEq(oerc721.balanceOf(bob), 1);
        assertEq(oerc721.balanceOf(alice), 0);
        vm.stopPrank();
    }
}

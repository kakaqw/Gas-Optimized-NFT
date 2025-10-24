// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {oERC721} from "../src/Optimization-ERC721.sol";
import {eERC721} from "../src/ERC721.sol";

contract Deploy is Script {
    function run() public {
        vm.startBroadcast();

        // 部署优化版本的 ERC721
        uint256 gasStart1 = gasleft();
        oERC721 optimized = new oERC721("OERC721", "OERC721");
        uint256 gasUsed1 = gasStart1 - gasleft();
        console.log("Optimized ERC721 deployment gas:", gasUsed1);

        // 部署标准版本的 ERC721
        uint256 gasStart2 = gasleft();
        eERC721 standard = new eERC721("ERC721", "ERC721");
        uint256 gasUsed2 = gasStart2 - gasleft();
        console.log("Standard ERC721 deployment gas:", gasUsed2);

        // 计算差异
        uint256 saved = gasUsed2 - gasUsed1;
        uint256 percentage = (saved * 100) / gasUsed2;
        console.log("Percentage saved:", percentage, "%");
        vm.stopBroadcast();
    }
}

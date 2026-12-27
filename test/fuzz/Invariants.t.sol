// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {DeployDSC} from "../../script/DeployDSC.s.sol";
import {DecentralizedStableCoin} from "../../src/DecentralizedStableCoin.sol";
import {DSCEngine} from "../../src/DSCEngine.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Handler} from "./Handler.t.sol";

contract Invariants is StdInvariant, Test {
    DeployDSC deployer;
    DecentralizedStableCoin dsc;
    DSCEngine dsce;
    HelperConfig config;
    address weth;
    address btc;
    Handler handler;

    function setUp() external {
        deployer = new DeployDSC();
        (dsc, dsce, config) = deployer.run();
        (,, weth, btc,) = config.activeNetworkConfig();
        //targetContract(address(dsce));
        handler = new Handler(dsce, dsc);
        targetContract(address(handler));
    }

    function invariant_protocolMustHaveMoreValueThanTotalSupply() public view {
        uint256 totalSupply = dsc.totalSupply();
        uint256 totalWethDeposited = IERC20(weth).balanceOf(address(dsce));
        uint256 totalBtcDeposited = IERC20(btc).balanceOf(address(dsce));

        uint256 wethValueInUsd = dsce.getUsdValue(weth, totalWethDeposited);
        uint256 btcValueInUsd = dsce.getUsdValue(btc, totalBtcDeposited);

        console.log("weth value:", wethValueInUsd);
        console.log("btc value:", btcValueInUsd);
        console.log("total supply:", totalSupply);
        console.log("Times mint is called:", handler.timesMintIsCalled());

        assert(wethValueInUsd + btcValueInUsd >= totalSupply);
    }

    function invariant_gettersShouldNotRevert() public view {
        dsce.getCollateralTokens();
        dsce.getCollateralBalanceOfUser(address(1), address(weth));
        dsce.getAccountCollateralValue(address(1));
        dsce.getAccountInformation(address(1));
        dsce.getUsdValue(weth, 100);
        dsce.getUsdValue(btc, 100);
    }
}

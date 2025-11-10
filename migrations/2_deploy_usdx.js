const USDx = artifacts.require("USDx");
const Web3 = require('web3');

module.exports = async function (deployer) {
  const initialSupply = Web3.utils.toWei('1000000', 'mwei'); // 1,000,000 with 6 decimals

  await deployer.deploy(USDx, initialSupply);
  const usdX = await USDx.deployed();
  console.log("USDx deployed at:", usdX.address);
};

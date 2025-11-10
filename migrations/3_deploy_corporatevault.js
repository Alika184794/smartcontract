const CorporateVault = artifacts.require("CorporateVault");

module.exports = async function (deployer, network, accounts) {
  // Example configuration
  const approvers = [
    "0x0644e0bb820becb0dfb0d2c06ccf75db6e98029e",
    "0xe01adae3e23400a553135d3a545812a39f2fdcd4",
    "0x7cb2e2e0a0c89269f16e575bdc98f0dadf2af7f0"
  ];
  const requiredApprovals = 2; // Number of approvals needed
  const stablecoinAddress = "0x2C7fb8eE8791bEd2b937eC8BD9184CEb6bf4c72d"; // The ERC20 token

  await deployer.deploy(CorporateVault, approvers, requiredApprovals, stablecoinAddress);
};

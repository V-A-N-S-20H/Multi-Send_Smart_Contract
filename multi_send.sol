      
// SPDX-License-Identifier: 
pragma solidity ^0.8.0;

contract MultiSend {
    event TransferSent(address indexed to, uint256 amount);
    event DistributionCompleted(uint256 totalSent, uint256 remainder);

    function multiSend(address[] calldata recipients) external payable {
        uint256 count = recipients.length;
        require(count > 0, "No recipients");
        uint256 total = msg.value;
        uint256 share = total / count;
        require(share > 0, "Insufficient ETH for distribution");

        for (uint256 i = 0; i < count; i++) {
            (bool sent, ) = payable(recipients[i]).call{value: share}("");
            require(sent, "Transfer failed");
            emit TransferSent(recipients[i], share);
        }

        uint256 remainder = total - (share * count);
        if (remainder > 0) {
            (bool refunded, ) = payable(msg.sender).call{value: remainder}("");
            require(refunded, "Refund failed");
        }

        emit DistributionCompleted(total - remainder, remainder);
    }
}

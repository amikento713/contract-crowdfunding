// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Crowdfunding {
    struct Campaign {
        uint id;
        address creator;
        string title;
        uint goal;
        uint pledged;
        uint deadline;
        bool claimed;
    }

    mapping(uint => Campaign) public campaigns;

    uint public campaignCount;

    function createCampaign(
        string memory _title,
        uint _goal,
        uint _duration
    ) public {
        campaignCount++;

        campaigns[campaignCount] = Campaign({
            id: campaignCount,
            creator: msg.sender,
            title: _title,
            goal: _goal,
            pledged: 0,
            deadline: block.timestamp + _duration,
            claimed: false
        });
    }

    function donate(uint _id) public payable {
        Campaign storage campaign = campaigns[_id];

        require(campaign.id != 0, "Campaign doen not exist.");
        require(block.timestamp < campaign.deadline, "Campaign has ended.");
        require(msg.value > 0, "Send some ETH.");

        campaign.pledged += msg.value;
    }

    function withdrawFunds(uint _id) public {
        Campaign storage campaign = campaigns[_id];

        require(campaign.id != 0, "Campaign does not exist");
        require(msg.sender == campaign.creator, "Not creator");
        require(block.timestamp >= campaign.deadline, "Campaign still active");
        require(!campaign.claimed, "Already claimed");

        campaign.claimed = true;
        payable(campaign.creator).transfer(campaign.pledged);
    }

    function getCampaign(uint _id)
        public
        view
        returns (uint, address, string memory, uint, uint, uint, bool)
    {
        Campaign memory campaign = campaigns[_id];
        return (
            campaign.id,
            campaign.creator,
            campaign.title,
            campaign.goal,
            campaign.pledged,
            campaign.deadline,
            campaign.claimed
        );
    }
}

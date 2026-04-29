// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract VotingContract {
    struct Candidate {
        string candidateName;
        string partyName;
        string symbolName;
    }

    struct Voter {
        string voterName;
        string voterCnic;
        string email;
        string country;
        string votingDate;
        string votingTime;
    }

    mapping(string => bool) public hasVotedByCnic;
    mapping(string => bool) public hasVotedByEmail;
    mapping(address => bool) public hasVotedByAddress;

    mapping(string => mapping(string => uint256)) public voteCountsByCandidate;
    mapping(string => mapping(string => Candidate)) public candidatesByHalqa;
    mapping(string => string[]) public candidateNamesByHalqa; // Array of candidate names per halqa
    mapping(string => mapping(string => Voter[])) public votersByCandidate;

    uint256 public totalVotes;

    event VoteCast(
        string voterName,
        string voterCnic,
        string email,
        string halqa,
        string candidateName
    );

    function castVote(
        string memory _voterName,
        string memory _voterCnic,
        string memory _email,
        string memory _country,
        string memory _votingDate,
        string memory _votingTime,
        string memory _naHalqa,
        Candidate memory _naCandidate,
        string memory _paHalqa,
        Candidate memory _paCandidate
    ) public {
        require(bytes(_voterName).length > 0, "Voter name is required.");
        require(bytes(_voterCnic).length > 0, "Voter CNIC is required.");
        require(bytes(_email).length > 0, "Email is required.");
        require(bytes(_naHalqa).length > 0, "NA Halqa is required.");
        require(bytes(_paHalqa).length > 0, "PA Halqa is required.");
        require(!hasVotedByCnic[_voterCnic], "Duplicate CNIC detected.");
        require(!hasVotedByEmail[_email], "Duplicate email detected.");
        require(!hasVotedByAddress[msg.sender], "Address has already voted.");

        // Store candidates and increment vote counts
        _storeCandidate(_naHalqa, _naCandidate);
        _storeCandidate(_paHalqa, _paCandidate);

        voteCountsByCandidate[_naHalqa][_naCandidate.candidateName]++;
        voteCountsByCandidate[_paHalqa][_paCandidate.candidateName]++;

        // Add voter details
        votersByCandidate[_naHalqa][_naCandidate.candidateName].push(
            Voter({
                voterName: _voterName,
                voterCnic: _voterCnic,
                email: _email,
                country: _country,
                votingDate: _votingDate,
                votingTime: _votingTime
            })
        );

        votersByCandidate[_paHalqa][_paCandidate.candidateName].push(
            Voter({
                voterName: _voterName,
                voterCnic: _voterCnic,
                email: _email,
                country: _country,
                votingDate: _votingDate,
                votingTime: _votingTime
            })
        );

        hasVotedByCnic[_voterCnic] = true;
        hasVotedByEmail[_email] = true;
        hasVotedByAddress[msg.sender] = true;

        totalVotes++;

        emit VoteCast(
            _voterName,
            _voterCnic,
            _email,
            _naHalqa,
            _naCandidate.candidateName
        );
    }

    function _storeCandidate(string memory halqa, Candidate memory candidate) internal {
        if (voteCountsByCandidate[halqa][candidate.candidateName] == 0) {
            candidatesByHalqa[halqa][candidate.candidateName] = candidate;
            candidateNamesByHalqa[halqa].push(candidate.candidateName);
        }
    }

    function getTotalVotes() public view returns (uint256) {
        return totalVotes;
    }

function getHalqaResults(string memory _halqa)
    public
    view
    returns (Candidate[] memory, uint256[] memory)
{
    require(candidateNamesByHalqa[_halqa].length > 0, "No candidates found for the selected halqa.");

    uint256 totalCandidates = candidateNamesByHalqa[_halqa].length;

    Candidate[] memory halqaCandidates = new Candidate[](totalCandidates);
    uint256[] memory voteCounts = new uint256[](totalCandidates);

    for (uint256 i = 0; i < totalCandidates; i++) {
        string memory candidateName = candidateNamesByHalqa[_halqa][i];
        halqaCandidates[i] = candidatesByHalqa[_halqa][candidateName];
        voteCounts[i] = voteCountsByCandidate[_halqa][candidateName];
    }

    return (halqaCandidates, voteCounts);
}

}

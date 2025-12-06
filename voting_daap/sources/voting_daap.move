module voting_daap::voting;

use sui::table::{Self, Table};
use std::string::String;

public struct Proposal has key, store {
    id: UID,
    question: String,
    options: vector<String>,
    votes: vector<u64>,
    voters: Table<address, bool>,
}

public fun create_proposal(
    question: String,
    options: vector<String>,
    ctx: &mut TxContext,
): Proposal {
    let opts_len = vector::length(&options);
    let mut votes = vector::empty<u64>();
    let mut i = 0;
    while (i < opts_len) {
        vector::push_back(&mut votes, 0);
        i = i + 1;
    };

    Proposal {
        id: object::new(ctx),
        question,
        options,
        votes,
        voters: table::new(ctx),
    }
}

public fun vote(proposal: &mut Proposal, option_index: u64, ctx: &mut TxContext) {
    let sender = ctx.sender();

    // prevent double voting
    if (table::contains(&proposal.voters, sender)) {
        abort 1
    };

    let idx = option_index;
    let old = *vector::borrow(&proposal.votes, idx);
    let updated = old + 1;

    *vector::borrow_mut(&mut proposal.votes, idx) = updated;
    proposal.voters.add(sender, true);
}

public fun get_results(proposal: &Proposal): (String, vector<String>, vector<u64>) {
    (proposal.question, proposal.options, proposal.votes)
}

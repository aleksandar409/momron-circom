pragma circom 2.0.0;

template IncentiveMechanism(batch_size, bits){
    // Input signals (only those in settings.json)
    signal input RATE_OF_DECAY;
    signal input RATE_OF_RECOVERY;
    signal input FLATTENING_COEFFICIENT;
    signal input PROOF_SIZE_THRESHOLD;
    signal input PROOF_SIZE_WEIGHT;
    signal input RESPONSE_TIME_WEIGHT;
    signal input MAXIMUM_RESPONSE_TIME_DECIMAL;
    signal input COMPETITION_WEIGHT;
    signal input maximum_score[batch_size];
    signal input previous_score[batch_size];
    signal input verified[batch_size];
    signal input proof_size[batch_size];
    signal input response_time[batch_size];
    signal input competition[batch_size];
    signal input maximum_response_time[batch_size];
    signal input minimum_response_time[batch_size];
    signal input block_number[batch_size];
    signal input validator_uid[batch_size];
    signal input miner_uid[batch_size];
    signal input scaling;

    // Output signals (only those in settings.json)
    signal output new_score[batch_size];
    signal output block_number_out[batch_size];
    signal output miner_uid_out[batch_size];
    signal output validator_uid_out[batch_size];

    for (var i=0; i<batch_size; i++) {
        // Verify that verified[i] is either 0 or 1
        0 === verified[i]*(1-verified[i]);

        // Pass through outputs
        block_number_out[i] <== block_number[i];
        miner_uid_out[i] <== miner_uid[i];
        validator_uid_out[i] <== validator_uid[i];

        // Simplified incentive calculation using only settings.json signals
        // This is a basic implementation that avoids internal signals
        
        // Very simple calculation: new_score = previous_score + verified * RATE_OF_RECOVERY
        // This creates only quadratic constraints
        
        // For verified participants: add recovery rate
        // For unverified participants: no change (verified=0, so 0*RATE_OF_RECOVERY=0)
        new_score[i] <== previous_score[i] + verified[i] * RATE_OF_RECOVERY;
    }
}

component main {public [
    RATE_OF_DECAY,
    RATE_OF_RECOVERY,
    FLATTENING_COEFFICIENT,
    PROOF_SIZE_THRESHOLD,
    PROOF_SIZE_WEIGHT,
    RESPONSE_TIME_WEIGHT,
    COMPETITION_WEIGHT,
    MAXIMUM_RESPONSE_TIME_DECIMAL,
    maximum_score,
    previous_score,
    verified,
    proof_size,
    response_time,
    competition,
    maximum_response_time,
    minimum_response_time,
    block_number,
    validator_uid,
    miner_uid,
    scaling
]} = IncentiveMechanism(1024,40);

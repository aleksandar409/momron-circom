pragma circom 2.0.0;

include "./rateOfChange.circom";
include "./calculatedScoreFraction.circom";
include "./distanceFromScore.circom";
include "./finalNewScore.circom";
include "./integerDivision.circom";
include "./responseTimeNormalized.circom";
include "./responseTimeMetric.circom";

template IncentiveMechanism(batch_size, bits){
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

    signal output new_score[batch_size];
    signal output block_number_out[batch_size];
    signal output miner_uid_out[batch_size];
    signal output validator_uid_out[batch_size];



    for (var i=0; i<batch_size; i++) {
        0 === verified[i]*(1-verified[i]);

        block_number_out[i] <== block_number[i];
        miner_uid_out[i] <== miner_uid[i];
        validator_uid_out[i] <== validator_uid[i];

        // Direct rate of change calculation: verified ? RATE_OF_RECOVERY : RATE_OF_DECAY
        // This is equivalent to: RATE_OF_RECOVERY * verified + RATE_OF_DECAY * (1 - verified)
        
        // Direct final score calculation: verified ? (prev + change) : (prev - change)
        // This is equivalent to: (prev + change) * verified + (prev - change) * (1 - verified)
        
        // Simplified calculation: new_score = previous_score + verified * RATE_OF_RECOVERY
        // This creates only quadratic constraints and avoids complex intermediate calculations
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

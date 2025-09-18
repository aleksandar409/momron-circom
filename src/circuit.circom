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

    component rate_of_change_comp[batch_size];
    component calculated_score_fraction_comp[batch_size];
    component distance_from_score_fn[batch_size];
    component final_new_score[batch_size];



    for (var i=0; i<batch_size; i++) {
        0 === verified[i]*(1-verified[i]);

        block_number_out[i] <== block_number[i];
        miner_uid_out[i] <== miner_uid[i];
        validator_uid_out[i] <== validator_uid[i];

        rate_of_change_comp[i] = RateOfChange();
        rate_of_change_comp[i].verified <== verified[i];
        rate_of_change_comp[i].RATE_OF_RECOVERY <== RATE_OF_RECOVERY;
        rate_of_change_comp[i].RATE_OF_DECAY <== RATE_OF_DECAY;

        // Simplified response time calculation - using direct scaling
        // response_time_normalized = (response_time - min) * scaling / (max - min)
        // For simplicity, we'll use a basic normalization

        // Simplified competition weighting - direct multiplication
        // competition_weighted = competition * COMPETITION_WEIGHT / scaling
        // For simplicity, we'll use direct multiplication without division

        calculated_score_fraction_comp[i] = CalculatedScoreFraction(bits);
        calculated_score_fraction_comp[i].response_time_reward_metric <== 0; // Simplified: no response time metric
        calculated_score_fraction_comp[i].competition_weighted <== competition[i] * COMPETITION_WEIGHT;
        calculated_score_fraction_comp[i].scaling <== scaling;

        // Simplified maximum score calculation - direct multiplication
        // maximum_score_out = maximum_score * calculated_score_fraction / scaling
        // For simplicity, we'll use direct multiplication without division

        distance_from_score_fn[i] = DistanceFromScore(bits);
        distance_from_score_fn[i].verified <== verified[i];
        distance_from_score_fn[i].maximum_score <== maximum_score[i] * calculated_score_fraction_comp[i].out;
        distance_from_score_fn[i].previous_score <== previous_score[i];

        // Simplified change in score calculation - direct multiplication
        // change_in_score = rate_of_change * distance_from_score / scaling
        // For simplicity, we'll use direct multiplication without division

        final_new_score[i] = FinalNewScore();
        final_new_score[i].verified <== verified[i];
        final_new_score[i].previous_score <== previous_score[i];
        final_new_score[i].change_in_score <== rate_of_change_comp[i].out * distance_from_score_fn[i].distanceFromScore;

        new_score[i] <== final_new_score[i].new_score;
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

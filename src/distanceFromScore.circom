pragma circom 2.0.0;

include "./where.circom";
include "./clampTensor.circom";

template DistanceFromScore(b){

    signal input verified;
    signal input maximum_score;
    signal input previous_score;
    signal output distanceFromScore;

    signal temp_sub;

    component n2b_previous_score;
    component n2b_maximum_score;
    component where;
    component less_than;

    n2b_previous_score = Num2Bits(b);
    n2b_previous_score.in <== previous_score;
    n2b_maximum_score = Num2Bits(b);
    n2b_maximum_score.in <== maximum_score;

    // Use LessThan to ensure we don't get negative values
    less_than = LessThan(b);
    less_than.in[0] <== maximum_score;
    less_than.in[1] <== previous_score;

    // If maximum_score >= previous_score, use (max - prev), otherwise use 0
    // less_than.out = 1 when max_score < prev_score, so we want (1 - less_than.out)
    temp_sub <== (maximum_score - previous_score) * (1 - less_than.out);

    where = Where();
    where.selector <== verified;
    where.choices[0] <== temp_sub;
    where.choices[1] <== previous_score;
    distanceFromScore <== where.out;
}

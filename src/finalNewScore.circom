pragma circom 2.0.0;

include "./where.circom";


template FinalNewScore(){

    signal input verified;
    signal input previous_score;
    signal input change_in_score;
    signal output new_score;

    signal temp_sub;
    signal temp_add;

    component where;
    temp_sub <==  (previous_score - change_in_score)*1;

    temp_add <== previous_score + change_in_score;

    where = Where();
    where.selector <== verified;
    where.choices[0] <== temp_add;
    where.choices[1] <== temp_sub;
    new_score <== where.out;
}

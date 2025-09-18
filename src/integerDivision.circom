pragma circom 2.0.0;
include "./clampTensor.circom";


template IsZero() {
  signal input in;
  signal output out;

  signal inv;
  inv <-- in != 0 ? 1 / in : 0;
  out <== 1 - (in * inv);

  in * out === 0;
}

template IntDiv(n) {
  signal input in[2];
  signal output out;

  component is_zero_check = IsZero();
  is_zero_check.in <== in[1];
  signal is_non_zero <== is_zero_check.out;
  0 === is_non_zero;

  var quot_hint = in[0] \ in[1];
  var rem_hint = in[0] % in[1];
  signal quot;
  signal rem;
  quot <-- quot_hint;
  rem <-- rem_hint;
  in[0] === quot * in[1] + rem;

  component quot_bits = Num2Bits(n);
  quot_bits.in <== quot;
  
  component rem_bits = Num2Bits(n);
  rem_bits.in <== rem;
  
  component in1_bits = Num2Bits(n);
  in1_bits.in <== in[1];

  component less_than_check = LessThan(n);
  less_than_check.in[0] <== rem;
  less_than_check.in[1] <== in[1];
  signal rem_is_valid <== less_than_check.out;
  1 === rem_is_valid;

  out <== quot;
}

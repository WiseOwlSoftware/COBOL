*>--- conformance-case
*> id: pb7986_convert_any_function_storage
*> rules: [RV-15.19.4-2, RV-15.19.4-4, AR-15.19.3-7]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.19.4 RV2, RV4: the digits represent the value in argument-1, under ANY its storage bits (§2023:15.19.3 AR7).
*> A national function's returned value has "an implicit usage national" (§2023:15.2 GR3), two bytes a position, as the item
*> N has; a boolean function's has "an implicit usage bit" (GR2): B"101" is the byte A0, padded to A000 for NAT HEX.
identification division.
program-id. rc25a.
data division.
working-storage section.
01 n pic n value n"a".
01 b pic 1(3) usage bit value b"101".
procedure division.
  display "item " function convert(n any anum hex)
  display "natf " function convert(function national-of("a") any anum hex)
  display "natn " function display-of(function convert(function national-of("a") any nat hex))
  display "char " function convert(function char-national(66) any anum hex)
  display "upp  " function convert(function upper-case(n) any anum hex)
  display "bit  " function convert(b any anum hex)
  display "boof " function convert(function boolean-of-integer(5 3) any anum hex)
  display "boon " function display-of(function convert(function boolean-of-integer(5 3) any nat hex))
  stop run.

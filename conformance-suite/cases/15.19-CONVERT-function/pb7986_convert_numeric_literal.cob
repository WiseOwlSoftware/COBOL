*>--- conformance-case
*> id: pb7986_convert_numeric_literal
*> rules: [RV-15.19.4-1, RV-15.19.4-2, AR-15.19.3-4, AR-15.19.3-5]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.3.2.3 SR8 makes a literal a valid argument-1 and Table 21 lists Num1 for CONVERT. The numeric literal 41 is the
*> characters 4 and 1, as the item U is: 3431 in hexadecimal digits, and as a HEX source the character "A" (RV1, RV2).
*> A numeric function is an argument too (Table 21 Num1); its representation is the implementor's, so only its return is asked.
identification division.
program-id. rc25b.
data division.
working-storage section.
01 u pic 99 value 41.
01 k pic 9 value 5.
procedure division.
  display function convert(u anum anum hex) function convert(u hex anum)
  display function convert(41 anum anum hex) function convert(41 hex anum)
  if function length(function convert(function abs(k) any anum hex)) > 0 display "ran" end-if
  stop run.

*>--- conformance-case
*> id: pb7988_concat_figurative_first_national
*> rules: [RV-15.18.4-2, AR-15.18.3-2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.18.3 AR2: "If any argument is usage national, all arguments shall be usage national", so SPACE beside N is used
*> "in a context requiring national characters" and "represents a national character value" (§2023:8.3.3.6.4 GR1). Argument-1
*> is then national and "the function will return a national value" (§2023:15.18.4 RV2): 3 positions, 6 bytes, both orders.
identification division.
program-id. rc25d.
data division.
working-storage section.
01 n pic n(2) value n"nn".
procedure division.
  display function length(function concat(n space)) " " function byte-length(function concat(n space))
  display function length(function concat(space n)) " " function byte-length(function concat(space n))
  display "[" function display-of(function concat(zero n)) "]"
  stop run.

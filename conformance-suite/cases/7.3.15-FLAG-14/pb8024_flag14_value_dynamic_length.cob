*>--- conformance-case
*> id: pb8024_flag14_value_dynamic_length
*> rules: [GR-7.3.15.4-4, GR-13.18.19.4-1]
*> accept: {from: 2023}
*> requires: [A.4.5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.15.4 GR4 k flags "a figurative constant specified in the VALUE clause of a data item with no specified
*> length". The length of an item with a DYNAMIC LENGTH clause "can vary" (§2023:13.18.19.4 GR1), so its description
*> specifies none (COBOL1621). ALL "ab" is then the literal's length, two characters (§2023:8.3.3.6.4 GR3).
identification division.
program-id. PB8024C.
data division.
working-storage section.
>>flag-14 value-fig-con-length on
01 c pic x dynamic length value all "ab".
procedure division.
display "[" c "]"
stop run.

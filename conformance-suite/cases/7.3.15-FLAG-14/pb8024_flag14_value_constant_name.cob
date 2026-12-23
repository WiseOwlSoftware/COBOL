*>--- conformance-case
*> id: pb8024_flag14_value_constant_name
*> rules: [GR-7.3.15.4-4, GR-13.10.4-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.15.4 GR4 j flags "a VALUE clause for a numeric-edited data item that does not contain any editing
*> symbols and is specified as a literal"; a constant-name is as if its literal were written (§2023:13.10.4 GR1), so
*> VALUE FIVE is flagged as VALUE 5 is (COBOL1621).
identification division.
program-id. PB8024B.
data division.
working-storage section.
01 five constant as 5.
>>flag-14 value-editing on
01 w pic zz9 value five.
procedure division.
display w
stop run.

*>--- conformance-case
*> id: same_as_item_of_a_national_group_with_a_sign_clause
*> rules: [2002-GR-13.16.47.3-5, 2014-GR-13.18.49.3-5, GR-13.18.49.4-5,
*>    GR-13.18.52.4-6, 2014-GR-13.18.52.3-6, 2002-GR-13.16.50.3-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.49.4 GR5: "If an alphanumeric group item, national group
*> item, or strongly-typed group item to which data-name-1 is subordinate
*> contains a SIGN clause, the effect is as though that SIGN clause had
*> been specified for the subject of the entry." The rule is
*> §2014:13.18.49.3 GR5 and §2002:13.16.47.3 GR5.
*> The national group has SIGN IS TRAILING SEPARATE, so the subject has
*> four national positions and the minus sign in the last. A compiler that
*> drops the clause of the group gives the item three positions and no sign
*> of its own.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAMENAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  W GROUP-USAGE NATIONAL SIGN IS TRAILING SEPARATE.
    05  WC PIC S9(3) USAGE NATIONAL.
01  G.
    05  X SAME AS WC.
PROCEDURE DIVISION.
MAIN-P.
    MOVE -12 TO X
    IF FUNCTION LENGTH (X) = 4 DISPLAY "FOUR POSITIONS" ELSE DISPLAY "OTHER LENGTH" END-IF
    IF X (1:4) = N"012-" DISPLAY "SIGN AT THE END" ELSE DISPLAY "OTHER CONTENT" END-IF
    MOVE 345 TO X
    IF X (1:4) = N"345+" DISPLAY "SIGN AT THE END" ELSE DISPLAY "OTHER CONTENT" END-IF
    STOP RUN.

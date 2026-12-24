*>--- conformance-case
*> id: pb4527_group_sign_clause_in_add
*> rules: [GR-13.18.52.4-1, 2014-GR-13.18.52.3-1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4527, PB4613. Fails on the fault that record is of: SIGN clause on a group: ADD reads a subordinate item's
*> separate sign wrongly (-5 + 12 gives 75).
*> §2023:13.18.52.4 rule 1 (2014, 2023): the SIGN clause specifies the sign's position and representation "for the numeric
*> item to which it applies, or for each numeric item subordinate to the group to which it applies". Rule 7: "If a SIGN
*> clause applies to such an item and conversion is necessary for purposes of computation or comparisons, conversion takes
*> place automatically." WS-A is -5 with a trailing separate sign, so 12 + (-5) = 7.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4527FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-GRP SIGN IS TRAILING SEPARATE CHARACTER.
   05 WS-A PIC S9(3) VALUE -5.
01 WS-B PIC S9(3) SIGN IS LEADING SEPARATE VALUE 12.
01 WS-C PIC S9(3) VALUE 0.
PROCEDURE DIVISION.
    DISPLAY "A [" WS-A "] GRP [" WS-GRP "]"
    ADD WS-A TO WS-B
    DISPLAY "B [" WS-B "]"
    MOVE WS-A TO WS-C
    DISPLAY "C [" WS-C "]"
    ADD 1 TO WS-A
    DISPLAY "GRP [" WS-GRP "]"
    STOP RUN.

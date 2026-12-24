*>--- conformance-case
*> id: pb8481_sum_varying_counter_conditions
*> rules: [GR-13.18.64.4-5, GR-13.18.64.4-4, GR-13.18.54.4-7,
*>    2014-GR-13.18.64.3-5, 2014-GR-13.18.64.3-4, 2014-GR-13.18.54.3-7,
*>    2002-GR-13.16.62.3-5, 2002-GR-13.16.62.3-4, 2002-GR-13.16.52.3-7]
*> accept: {from: 2002}
*> requires: [A.4.11, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> The conditions of a VARYING counter that subscripts a SUM addend, set to
*> exist by the GENERATE statement that adds it.
*>
*> The addend is an identifier with no UPON phrase, so it is added "whenever
*> any GENERATE statement is executed for the current report" (2023
*> 13.18.54.4 GR7c, 2014 13.18.54.3 GR7c, 2002 13.16.52.3 GR7c), with the
*> counter at the value of the occurrence (2023 13.18.64.4 GR4). TE has
*> three elements, and each entry two occurrences.
*>   L1: V is 2 and 3: no condition.
*>   L2: FROM H, and H is 1.5: "If the evaluation of arithmetic-expression-1
*>       or arithmetic-expression-2 produces a" noninteger value, then
*>       EC-REPORT-VARYING is set to exist and the execution of the GENERATE
*>       statement is unsuccessful (2023 13.18.64.4 GR5, 2014 13.18.64.3
*>       GR5, 2002 13.16.62.3 GR5): VARYING.
*>   L3: BY H: the second occurrence is 1 + 1.5: VARYING.
*>   L4: V is 3 and 4, and 4 is past the last element of TE, so
*>       EC-BOUND-SUBSCRIPT is set to exist: SUBSCRIPT.
*> Each condition is fatal and its procedure resumes at the next statement.
*> The lines are not displayed: what they hold is undefined.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8481D.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT P1 ASSIGN TO "PB8481D1.TXT".
    SELECT P2 ASSIGN TO "PB8481D2.TXT".
    SELECT P3 ASSIGN TO "PB8481D3.TXT".
    SELECT P4 ASSIGN TO "PB8481D4.TXT".
DATA DIVISION.
FILE SECTION.
FD P1 REPORT IS R1.
FD P2 REPORT IS R2.
FD P3 REPORT IS R3.
FD P4 REPORT IS R4.
WORKING-STORAGE SECTION.
01 H PIC 9V9 VALUE 1.5.
01 TV VALUE "123".
   05 TE PIC 9 OCCURS 3.
REPORT SECTION.
RD R1 CONTROL IS FINAL.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X VALUE "D".
01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
   05 COLUMN 1 PIC 99 OCCURS 2 STEP 3 VARYING V FROM 2 SUM TE (V).
RD R2 CONTROL IS FINAL.
01 D2 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X VALUE "D".
01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
   05 COLUMN 1 PIC 99 OCCURS 2 STEP 3 VARYING V FROM H SUM TE (V).
RD R3 CONTROL IS FINAL.
01 D3 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X VALUE "D".
01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
   05 COLUMN 1 PIC 99 OCCURS 2 STEP 3 VARYING V FROM 1 BY H SUM TE (V).
RD R4 CONTROL IS FINAL.
01 D4 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X VALUE "D".
01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
   05 COLUMN 1 PIC 99 OCCURS 2 STEP 3 VARYING V FROM 3 SUM TE (V).
PROCEDURE DIVISION.
DECLARATIVES.
E1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-REPORT-VARYING.
E1-P.
    DISPLAY "  VARYING"
    RESUME AT NEXT STATEMENT.
E2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
E2-P.
    DISPLAY "  SUBSCRIPT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    >>TURN EC-REPORT-VARYING EC-BOUND-SUBSCRIPT CHECKING ON
    OPEN OUTPUT P1 P2 P3 P4
    INITIATE R1 R2 R3 R4
    DISPLAY "L1"
    GENERATE D1
    DISPLAY "L2"
    GENERATE D2
    DISPLAY "L3"
    GENERATE D3
    DISPLAY "L4"
    GENERATE D4
    DISPLAY "END"
    STOP RUN.

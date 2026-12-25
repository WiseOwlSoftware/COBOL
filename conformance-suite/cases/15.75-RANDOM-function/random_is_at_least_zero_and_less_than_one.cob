*>--- conformance-case
*> id: random_is_at_least_zero_and_less_than_one
*> rules: [RV-15.75.4-1, AR-15.75.3-2, 2014-RV-15.70.3-1,
*>    2014-AR-15.70.2-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:15.75.4 RV1: "The returned value is greater than or equal to
*> zero and less than one." The seeds 0, 1, 7, 32767 and 1000 values
*> after each of them lie in that range (RANGE), and they are no one
*> value (SPREAD: some below one half and some not). The sequence
*> itself is the implementor's, so no value is shown. The seed starts
*> the sequence: the same seed gives the same first value (SEED).
*> Fails if a value is below zero, one or more, or always the same.
IDENTIFICATION DIVISION.
PROGRAM-ID. RANDRNG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SEEDS VALUE "00000000010000732767".
  05 S PIC 9(5) OCCURS 4 TIMES.
01 I PIC 9.
01 N PIC 9(4).
01 V PIC S9(4)V9(9).
01 F1 PIC S9(4)V9(9).
01 F2 PIC S9(4)V9(9).
01 OUTSIDE PIC 9(5) VALUE 0.
01 LOW-HALF PIC 9(5) VALUE 0.
01 HIGH-HALF PIC 9(5) VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
        COMPUTE V = FUNCTION RANDOM(S(I))
        MOVE V TO F1
        PERFORM COUNT-V
        PERFORM 1000 TIMES
            COMPUTE V = FUNCTION RANDOM
            PERFORM COUNT-V
        END-PERFORM
        COMPUTE F2 = FUNCTION RANDOM(S(I))
        IF F1 = F2 DISPLAY "SEED OK" ELSE DISPLAY "SEED WRONG" END-IF
    END-PERFORM
    IF OUTSIDE = 0 DISPLAY "RANGE OK" ELSE DISPLAY "RANGE WRONG" END-IF
    IF LOW-HALF > 0 AND HIGH-HALF > 0 DISPLAY "SPREAD OK"
    ELSE DISPLAY "SPREAD WRONG" END-IF
    STOP RUN.
COUNT-V.
    IF V < 0 OR V >= 1 ADD 1 TO OUTSIDE END-IF
    IF V < 0.5 ADD 1 TO LOW-HALF ELSE ADD 1 TO HIGH-HALF END-IF.

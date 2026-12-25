*>--- conformance-case
*> id: perform_after_operands_identified_each_time
*> rules: [GR-14.9.28.4-12, GR-14.9.28.4-13, 2014-GR-14.9.27.3-9,
*>    2002-GR-14.8.27.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.28.4 GR12: identifier-5 is identified "each time the content of the data item referenced by the
*> identifier [...] is set or augmented", identifier-7 "each time the content of the data item [...] is used in a
*> setting or augmenting operation", the operands of condition-2 "each time the condition is tested". GR13: "all
*> changes to the induction variable, the variables associated with the augment value, and the variables
*> associated with the initialization value have immediate effect".
*> The body changes the subscript X of all three and the initialization value K. W is WE(1), WE(2), WE(3).
*> Start: I = 1 and WE(1) = K = 1; 1 > LIM(1) = 5 is false. BODY 1 with W 100; it sets X to 2 and K to 2.
*> WE(2) is augmented by STP(2) = 3; 3 > LIM(2) = 2 is true: WE(2) = K = 2, I = 2; 2 > LIM(2) is false. BODY 2
*> with W 120; it sets X to 3 and K to 7.
*> WE(3) is augmented by STP(3) = 9; 9 > LIM(3) = 8 is true: WE(3) = K = 7, I = 3 ends the statement. END 3 with
*> W 127.
*> A compiler that keeps WE(1), STP(1), LIM(1) or the first K shows another W or a third body.
IDENTIFICATION DIVISION.
PROGRAM-ID. PRFAFTID.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W.
   05 WE PIC 9 OCCURS 3 TIMES.
01 STEPS VALUE "139".
   05 STP PIC 9 OCCURS 3 TIMES.
01 LIMS VALUE "528".
   05 LIM PIC 9 OCCURS 3 TIMES.
01 I PIC 9.
01 X PIC 9 VALUE 1.
01 K PIC 9 VALUE 1.
01 BODIES PIC 9 VALUE 0.
01 E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE ZEROS TO W
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
            AFTER WE(X) FROM K BY STP(X) UNTIL WE(X) > LIM(X)
        MOVE I TO E
        DISPLAY "BODY " E " W " W
        ADD 1 TO BODIES
        IF BODIES = 1
            MOVE 2 TO X
            MOVE 2 TO K
        ELSE
            MOVE 3 TO X
            MOVE 7 TO K
        END-IF
        IF BODIES > 2
            DISPLAY "TOO MANY"
            STOP RUN
        END-IF
    END-PERFORM
    MOVE I TO E
    DISPLAY "END " E " W " W
    STOP RUN.

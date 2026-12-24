*>--- conformance-case
*> id: pb8481_sum_varying_counter_without_value
*> rules: [GR-13.18.54.4-9, GR-13.18.54.4-6, GR-13.18.64.4-3,
*>    GR-14.9.16.4-8, 2014-GR-13.18.54.3-9, 2014-GR-13.18.54.3-6,
*>    2014-GR-13.18.64.3-3, 2014-GR-14.9.15.3-8, 2002-GR-13.16.52.3-9,
*>    2002-GR-13.16.52.3-6, 2002-GR-13.16.62.3-3, 2002-GR-14.8.15.3-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB8481, determination D-FUNCTION-NOT-ACTIVATED. The FROM or BY of
*> a VARYING counter is a function that is not activated, because a nonfatal
*> condition exists in its argument, so the counter has no value.
*>
*> "If the SUM clause specifies more than one addend, the result is the same
*> as when all the addends were summed separately according to the above rules
*> and the results added together" (2023 13.18.54.4 GR9, 2014 13.18.54.3 GR9,
*> 2002 13.16.52.3 GR9). An addend that names the counter then adds nothing
*> and every other addend is added.
*>
*> DERIVATION. TE (n) is 10 n and ONE is 1. FB (FA (K)) has no value at
*> K = 1 (a condition whose USE procedure completes normally) and at K = 2
*> (one that no USE statement names), and is 5 at K = 5. One GENERATE for
*> each K; "n / n" are the two occurrences.
*>   A  FROM FB (FA (K)), SUM TE (V) ONE: V is 5 / 6 at K = 5, so 50 + 3 and
*>      60 + 3 = 53 / 63
*>   B  the addends in the other order: the same
*>   C  FROM 1 BY FB (FA (K)): the first occurrence takes FROM alone, so
*>      3 * (10 + 1) = 33; the second is 1 + 5 = 6 at K = 5, 60 + 3 = 63
*>   D  lines VARYING I FROM FB (FA (K)), columns VARYING J, SUM TE (I)
*>      TE (J) ONE: 50 + 3 * 10 + 3 = 83, 50 + 3 * 20 + 3 = 113, and with
*>      I = 6 93 and 123: I has no value, J has
*>   E  J FROM I below the same lines, SUM TE (J) ONE: J has no value where
*>      I has none: 53 63, and with I = 6 63 73
*>   F  two counters of one clause, V FROM FB (FA (K)) W FROM 2 BY 2, SUM
*>      TE (V) TE (W): 50 + 3 * 20 = 110, 60 + 3 * 40 = 180
*>   G  V FROM 1 BY FB (FA (K)) W FROM 1 BY V, SUM TE (W) ONE: 33, and at
*>      K = 5 V is 6 and W 1 + 6 = 7: 70 + 3 = 73
*>   H  FROM FA (K): the condition is not in an argument. FA was activated
*>      and the value it returned stands, 1, 2 and 5: 10 + 20 + 50 + 3 = 83,
*>      20 + 30 + 60 + 3 = 113
*>   R  a total of the entry U, SOURCE TE (V) with V FROM FB (FA (K)), and
*>      ONE: 53 / 63
*>   S  a total of the entry X, SOURCE TE (J), J VARYING below an entry
*>      VARYING I FROM FB (FA (K)): the operand of X does not name I, so the
*>      four occurrences are added each time: 3 * 2 * (10 + 20) = 180
*> The two lines of DT3 with J = 2 below I are present at every K, because
*> the condition TE (J) = 20 has a value, and the next line stands on the
*> third line of the group: LINE-COUNTER is 3, 6 and 9 after DTL of no line.
IDENTIFICATION DIVISION.
FUNCTION-ID. FA.
DATA DIVISION.
LINKAGE SECTION.
01 K PIC 9.
01 R PIC 9.
PROCEDURE DIVISION USING K RETURNING R RAISING EC-USER-A EC-USER-B.
P1.
    MOVE K TO R
    IF K = 1 GOBACK RAISING EXCEPTION EC-USER-A END-IF
    IF K = 2 GOBACK RAISING EXCEPTION EC-USER-B END-IF
    GOBACK.
END FUNCTION FA.
IDENTIFICATION DIVISION.
FUNCTION-ID. FB.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC 9.
01 R PIC 9.
PROCEDURE DIVISION USING N RETURNING R.
P1.
    IF N NOT = 5 DISPLAY "ACTIVATED WITH " N END-IF
    MOVE N TO R
    GOBACK.
END FUNCTION FB.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8481C.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION FA FUNCTION FB.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB8481C.TXT".
    SELECT CHK ASSIGN TO "PB8481C.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORT IS RP.
FD CHK.
01 CHK-REC PIC X.
WORKING-STORAGE SECTION.
01 K PIC 9.
01 ONE PIC 9 VALUE 1.
01 TV VALUE "102030405060708090".
   05 TE PIC 99 OCCURS 9.
01 RAN PIC 99 VALUE 0.
01 WS-EOF PIC X VALUE "N".
01 WS-I PIC 99 VALUE 0.
01 WS-LINE PIC X(30) VALUE SPACES.
REPORT SECTION.
RD RP CONTROL IS FINAL.
01 DTL TYPE DETAIL.
   05 U PIC 99 OCCURS 2 VARYING V FROM FB (FA (K)) SOURCE TE (V).
   05 OCCURS 2 VARYING I FROM FB (FA (K)).
      10 X PIC 99 OCCURS 2 VARYING J SOURCE TE (J).
01 DT3 TYPE DETAIL.
   05 OCCURS 2 VARYING I FROM FB (FA (K)).
      10 LINE PLUS 1 OCCURS 2 VARYING J PRESENT WHEN TE (J) = 20.
         15 COLUMN 1 PIC X VALUE SPACE.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC Z9 SOURCE LINE-COUNTER.
01 TYPE CONTROL FOOTING FINAL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "A".
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4 VARYING V FROM FB (FA (K))
         SUM TE (V) ONE UPON DTL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "B".
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4 VARYING V FROM FB (FA (K))
         SUM ONE TE (V) UPON DTL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "C".
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4 VARYING V FROM 1 BY FB (FA (K))
         SUM TE (V) ONE UPON DTL.
   05 LINE PLUS 1 OCCURS 2 VARYING I FROM FB (FA (K)).
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4 VARYING J
         SUM TE (I) TE (J) ONE UPON DTL.
   05 LINE PLUS 1 OCCURS 2 VARYING I FROM FB (FA (K)).
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4 VARYING J FROM I
         SUM TE (J) ONE UPON DTL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "F".
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4
         VARYING V FROM FB (FA (K)) W FROM 2 BY 2
         SUM TE (V) TE (W) UPON DTL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "G".
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4
         VARYING V FROM 1 BY FB (FA (K)) W FROM 1 BY V
         SUM TE (W) ONE UPON DTL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "H".
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4 VARYING V FROM FA (K)
         SUM TE (V) ONE UPON DTL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "R".
      10 COLUMN 3 PIC 999 OCCURS 2 STEP 4 SUM U SUM ONE UPON DTL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "S".
      10 COLUMN 3 PIC 999 SUM X.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-A.
D1-P.
    ADD 1 TO RAN.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    >>TURN EC-USER CHECKING ON
    OPEN OUTPUT PRT
    INITIATE RP
    MOVE 1 TO K GENERATE DTL GENERATE DT3
    MOVE 2 TO K GENERATE DTL GENERATE DT3
    MOVE 5 TO K GENERATE DTL GENERATE DT3
    TERMINATE RP
    CLOSE PRT
    IF RAN > 0 DISPLAY "THE PROCEDURE RAN" END-IF
    OPEN INPUT CHK
    PERFORM UNTIL WS-EOF = "Y"
       READ CHK
          AT END MOVE "Y" TO WS-EOF
          NOT AT END PERFORM TAKE-BYTE
       END-READ
    END-PERFORM
    CLOSE CHK
    PERFORM SHOW-LINE
    STOP RUN.
TAKE-BYTE.
    IF CHK-REC = X"0A" OR X"0C"
       PERFORM SHOW-LINE
    ELSE
       IF CHK-REC NOT = X"0D"
          ADD 1 TO WS-I
          MOVE CHK-REC TO WS-LINE (WS-I:1)
       END-IF
    END-IF.
SHOW-LINE.
    IF WS-LINE NOT = SPACES
       DISPLAY WS-LINE (1:10) "."
    END-IF
    MOVE SPACES TO WS-LINE
    MOVE 0 TO WS-I.
END PROGRAM PB8481C.

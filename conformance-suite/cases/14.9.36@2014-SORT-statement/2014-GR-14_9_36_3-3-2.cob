      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-3-2
      *> rules: [2014-GR-14.9.36.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.3 GR3 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014:14.9.36.3 GR3 a), c): many records per key, files in
      *> the order U2 U1 and a table of 200; a sort that is stable only
      *> for short runs counts BAD above 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3BIG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U1 ASSIGN TO "U1.DAT".
           SELECT U2 ASSIGN TO "U2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X.
          05 SF PIC X.
          05 SN PIC 9(5).
          05 SPAD PIC X(20).
       FD U1.
       01 R1 PIC X(27).
       FD U2.
       01 R2 PIC X(27).
       WORKING-STORAGE SECTION.
       01 WT.
          05 WE OCCURS 200.
             10 WK PIC X.
             10 WN PIC 9(5).
       01 REC.
          05 RK PIC X.
          05 RFF PIC X.
          05 RN PIC 9(5).
          05 RP PIC X(20) VALUE SPACES.
       01 PREV.
          05 PK PIC X.
          05 PFF PIC X.
          05 PN PIC 9(5).
       01 N PIC 9(5).
       01 CNT PIC 9(5).
       01 BAD PIC 9(5).
       01 BE PIC Z(4)9.
       01 CE PIC Z(4)9.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U1 U2.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 9000
               MOVE "A" TO RK
               IF FUNCTION MOD (N 3) = 0 MOVE "B" TO RK END-IF
               IF FUNCTION MOD (N 7) = 0 MOVE "C" TO RK END-IF
               MOVE N TO RN
               MOVE "1" TO RFF
               MOVE REC TO R1 WRITE R1
               MOVE "2" TO RFF
               MOVE REC TO R2 WRITE R2
           END-PERFORM.
           CLOSE U1 U2.
           SORT SW DESCENDING KEY SK DUPLICATES IN ORDER
               USING U2 U1 OUTPUT PROCEDURE CHK.
           MOVE BAD TO BE. MOVE CNT TO CE.
           DISPLAY "FILE BAD=" BE " N=" CE.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 200
               MOVE "A" TO WK (N)
               IF FUNCTION MOD (N 3) = 0 MOVE "B" TO WK (N) END-IF
               MOVE N TO WN (N)
           END-PERFORM.
           SORT WE DESCENDING KEY WK DUPLICATES IN ORDER.
           MOVE 0 TO BAD.
           PERFORM VARYING N FROM 2 BY 1 UNTIL N > 200
               IF WK (N) = WK (N - 1) AND WN (N) < WN (N - 1)
                   ADD 1 TO BAD
               END-IF
               IF WK (N) > WK (N - 1) ADD 1 TO BAD END-IF
           END-PERFORM.
           MOVE BAD TO BE.
           DISPLAY "TABLE BAD=" BE.
           STOP RUN.
       CHK.
           MOVE "N" TO E. MOVE 0 TO BAD CNT.
           MOVE "Z999999" TO PREV.
           PERFORM UNTIL E = "Y"
             RETURN SW AT END MOVE "Y" TO E
             NOT AT END
               ADD 1 TO CNT
               IF SK > PK ADD 1 TO BAD END-IF
               IF SK = PK
                   IF SF > PFF ADD 1 TO BAD END-IF
                   IF SF = PFF AND SN NOT > PN ADD 1 TO BAD END-IF
               END-IF
               MOVE SR (1:7) TO PREV
             END-RETURN
           END-PERFORM.

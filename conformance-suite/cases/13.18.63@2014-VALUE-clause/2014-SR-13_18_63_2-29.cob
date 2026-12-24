      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-29
      *> rules: [2014-SR-13.18.63.2-29]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR29 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Six literals: the three repetitions of the entry times the two
      *> of the repeating entry above it, "the same number multiplied by
      *> the number of repetitions" (SR29). Fails if that number is
      *> refused, or the second line begins again at "A".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4329A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D4329.TXT".
           SELECT CHK ASSIGN TO "D4329.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R1.
       FD CHK.
       01 CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-I PIC 99 VALUE 0.
       01 WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD R1.
       01 DT TYPE DE.
          02 LINE PLUS 1 OCCURS 2 TIMES.
             03 COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                VALUES "A" "B" "C" "D" "E" "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DT
           TERMINATE R1
           CLOSE PRT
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
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE (1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.

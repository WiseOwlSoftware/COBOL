      *>--- conformance-case
      *> id: 2014-SR-13_18_64_2-3
      *> rules: [2014-SR-13.18.64.2-3]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.64.2 SR3 (VARYING clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-13.18.64.2-3: a subordinate entry's BY expression
      *> may name the superordinate entry's VARYING counter
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44V3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s44v3.rpt".
           SELECT CHK ASSIGN TO "s44v3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-OL.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-OL PAGE LIMIT 20 LINES.
       01  DET TYPE DE.
      *> arithmetic-expression-2 of a subordinate entry's clause
      *> references the superordinate entry's counter
           02  LINE PLUS 1.
               03  OCCURS 2 TIMES STEP 10 VARYING K FROM 1.
                   04  COLUMN 1 PIC 9 OCCURS 2 TIMES STEP 3
                       VARYING L FROM 1 BY K SOURCE L.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-OL.
           GENERATE DET.
           TERMINATE R-OL.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.

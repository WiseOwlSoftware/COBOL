      *>--- conformance-case
      *> id: 2014-SR-13_18_54_2-5
      *> rules: [2014-SR-13.18.54.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.54.2 SR5 (SUM clause). A refusal: the rule forbids
      *> line 30 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL9504 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-13.18.54.2-5: refusal: identifier-1 is a VARYING counter, a data item the report section defines (no other rule is broken)
      *> portable: unverified
      *> source-format: fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P1.TXT".
           SELECT CHK ASSIGN TO "P1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01 K PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R CONTROL FINAL.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC ZZ9 OCCURS 2 STEP 5 VARYING U SUM U.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DL.
           TERMINATE R.
           CLOSE PRT.
           PERFORM SHOW-FILE.
           STOP RUN.
       SHOW-FILE.
           OPEN INPUT CHK.
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:30) "]"
           END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.

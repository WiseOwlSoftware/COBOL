      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-23
      *> rules: [2014-GR-14.9.47.3-23, GR-14.9.51.4-26,
      *>    2002-GR-14.8.47.3-22]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-37-line, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR23 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R67LN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF ARE 14 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Q ASSIGN TO "r67ln.prt" ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "r67ln.prt" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD Q LINAGE IS 3 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
       01 QR PIC X.
       FD R.
       01 RR PIC X.
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       01 OUTL PIC X(30) VALUE SPACES.
       01 I PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT Q
           MOVE "A" TO QR
           WRITE QR BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "A EOP"
           END-WRITE
           MOVE "B" TO QR
           WRITE QR BEFORE ADVANCING 5 LINES
               AT END-OF-PAGE DISPLAY "B EOP"
           END-WRITE
           MOVE "C" TO QR
           WRITE QR BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "C EOP"
           END-WRITE
           MOVE "D" TO QR
           WRITE QR AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "D EOP"
           END-WRITE
           MOVE "E" TO QR
           WRITE QR AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "E EOP"
           END-WRITE
           CLOSE Q
           OPEN INPUT R
           PERFORM UNTIL EOF-SW = "Y"
               READ R
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-CH
               END-READ
           END-PERFORM
           CLOSE R
           DISPLAY "LINES=" OUTL
           STOP RUN.
       SHOW-CH.
           EVALUATE RR
               WHEN SYM-CR CONTINUE
               WHEN SYM-LF MOVE "/" TO OUTL (I:1) ADD 1 TO I
               WHEN OTHER MOVE RR TO OUTL (I:1) ADD 1 TO I
           END-EVALUATE.

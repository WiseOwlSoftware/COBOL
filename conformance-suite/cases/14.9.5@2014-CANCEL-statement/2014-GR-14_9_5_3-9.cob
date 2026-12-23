      *>--- conformance-case
      *> id: 2014-GR-14_9_5_3-9
      *> rules: [2014-GR-14.9.5.3-9, 2014-GR-14.6.2.1.2.2-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.5.3 GR9 (CANCEL statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R50CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "R50CLS" USING M
           CANCEL "R50CLS"
           MOVE "2" TO M
           CALL "R50CLS" USING M
           STOP RUN.
       END PROGRAM R50CL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R50CLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "r50f1.dat" FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "r50f2.dat" FILE STATUS IS S2.
           SELECT FX ASSIGN TO "r50fx.dat" FILE STATUS IS SX.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD FX IS EXTERNAL.
       01 RX PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 SX PIC XX.
       LINKAGE SECTION.
       01 LK PIC X.
       PROCEDURE DIVISION USING LK.
       SUB-P.
           IF LK = "1"
               OPEN OUTPUT F1
               OPEN OUTPUT F2
               OPEN OUTPUT FX
               DISPLAY "OPEN " S1 " " S2 " " SX
               MOVE "XXX1" TO RX
               WRITE RX
           ELSE
               OPEN INPUT F1
               OPEN INPUT F2
               DISPLAY "AGAIN " S1 " " S2
               MOVE "XXX2" TO RX
               WRITE RX
               DISPLAY "EXTERNAL WRITE " SX
               CLOSE F1 F2 FX
               OPEN INPUT FX
               READ FX
               DISPLAY RX
               READ FX
               DISPLAY RX
               CLOSE FX
           END-IF
           GOBACK.
       END PROGRAM R50CLS.

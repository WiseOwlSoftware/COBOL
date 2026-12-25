      *>--- conformance-case
      *> id: g2lct03-linage-counter-add-receiving-qualified-control
      *> rules: [2002-SR-8.4.2.13.2-2, 2014-SR-8.4.2.14.2-2,
      *>    SR-8.4.3.14.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> g2lct03-linage-counter-add-receiving-qualified:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT03-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "G2LCT03C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 20 LINES.
       01  LREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           ADD LINAGE-COUNTER OF LPF TO N.
           IF N = 6
               DISPLAY "N IS 6"
           ELSE
               DISPLAY "N IS NOT 6"
           END-IF.
           CLOSE LPF.
           STOP RUN.

      *>--- conformance-case
      *> id: e85-linage-counter-as-report-source-control
      *> rules: [1985-GR-VII.1.3.7-p1, 1985-GR-VII.3.7.4-9]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.7 p1 and §1985:VII.3.7.4 GR9b: "LINAGE-COUNTER
      *> may be referenced only in Procedure Division statements". The
      *> SOURCE clause names a data item that a MOVE statement gives
      *> the value of the register. The control of
      *> e85-linage-counter-as-report-source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D4C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85D4C.PRT".
           SELECT Q ASSIGN TO "E85D4C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 20 LINES.
       01  P-R PIC X(4).
       FD  Q REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 5.
       01  N-X PIC XX.
       REPORT SECTION.
       RD  RP.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC 99
               SOURCE IS N.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P Q.
           MOVE LINAGE-COUNTER TO N.
           INITIATE RP.
           GENERATE DET.
           TERMINATE RP.
           CLOSE P Q.
           MOVE N TO N-X.
           DISPLAY N-X.
           STOP RUN.

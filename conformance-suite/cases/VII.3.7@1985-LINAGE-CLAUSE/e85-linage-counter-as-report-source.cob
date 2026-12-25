      *>--- conformance-case
      *> id: e85-linage-counter-as-report-source
      *> rules: [1985-GR-VII.1.3.7-p1, 1985-GR-VII.3.7.4-9]
      *> flag: {kind: syntax, at: [85], why: "the SOURCE clause names the register in the text of the program"}
      *> control: e85-linage-counter-as-report-source-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.7 p1 and §1985:VII.3.7.4 GR9b: "LINAGE-COUNTER
      *> may be referenced only in Procedure Division statements". The
      *> SOURCE clause of a report group item in the Data Division
      *> names it. The line marked << is the violation; the control
      *> e85-linage-counter-as-report-source-control has a legal one
      *> there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D4F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85D4F.PRT".
           SELECT Q ASSIGN TO "E85D4F.RPT".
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
<<             SOURCE IS LINAGE-COUNTER.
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

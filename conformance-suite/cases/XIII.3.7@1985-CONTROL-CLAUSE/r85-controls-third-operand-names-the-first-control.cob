      *>--- conformance-case
      *> id: r85-controls-third-operand-names-the-first-control
      *> rules: [1985-SR-XIII.3.7.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of r85-controls-third-operand-names-the-first: the
      *> third operand is qualified too and identifies a third data
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CTL3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "R85CTL3C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  KA PIC X VALUE "A".
           02  KB PIC X VALUE "B".
           02  KC PIC X VALUE "C".
       REPORT SECTION.
       RD  R-1 CONTROLS ARE KA KB KC OF WS-REC.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE KA.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.

      *>--- conformance-case
      *> id: r85-controls-third-operand-names-the-first
      *> rules: [1985-SR-XIII.3.7.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-controls-third-operand-names-the-first-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.7.3 SR2: "Each recurrence of data-name-1 must
      *> identify a different data item." The third operand, KA OF
      *> WS-REC, identifies the item of the first, KA. Fails if the
      *> operands are compared by their spelling, or each one with the
      *> operand before it alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CTL3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "R85CTL3.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  KA PIC X VALUE "A".
           02  KB PIC X VALUE "B".
           02  KC PIC X VALUE "C".
       REPORT SECTION.
<<     RD  R-1 CONTROLS ARE KA KB KA OF WS-REC.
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

      *>--- conformance-case
      *> id: g2002-padding-item-numeric
      *> rules: [2002-SR-12.3.4.10.2-3, 1985-SR-VII.2.7.3-3]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: g2002-padding-item-numeric-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR3 - "Data-name-1 shall be a one-character
      *> data item of category alphanumeric": PAD-CHAR has one character
      *> and is numeric. The PADDING CHARACTER clause is obsolete at
      *> 2002, so the control marks its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS PAD-CHAR.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC 9 VALUE 1.
       01  PAD-ONE PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.

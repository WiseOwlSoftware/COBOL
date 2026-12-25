      *>--- conformance-case
      *> id: 2002-SR-12_3_4_10_2-3
      *> rules: [2002-SR-12.3.4.10.2-3, 1985-SR-VII.2.7.3-3]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: 2002-SR-12_3_4_10_2-3-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR3 - "Data-name-1 shall be a one-character
      *> data item of category alphanumeric": PAD-CHAR has two
      *> characters. The PADDING CHARACTER clause is obsolete at 2002,
      *> so the control marks its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTEST.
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
       01  PAD-CHAR PIC XX VALUE "**".
       01  PAD-ONE PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.

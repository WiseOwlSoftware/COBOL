      *>--- conformance-case
      *> id: 2002-SR-12_3_4_10_2-3
      *> rules: [2002-SR-12.3.4.10.2-3, 1985-SR-VII.2.7.3-3]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: 2002-SR-12_3_4_10_2-3-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR3 (PADDING CHARACTER clause). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL6848 there; a compiler that
      *> accepts it fails. Placed from the confirmation pass's redraft
      *> (WRONG original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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

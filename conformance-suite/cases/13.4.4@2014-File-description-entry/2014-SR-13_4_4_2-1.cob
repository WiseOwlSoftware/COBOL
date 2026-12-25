      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-1
      *> rules: [2002-SR-13.3.4.2-1, 2014-SR-13.4.4.2-1,
      *>    SR-13.4.5.3-1, 1985-SR-VII.2.3.3-2, 1985-SR-VIII.2.3.3-2,
      *>    1985-SR-IX.2.3.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-13_4_4_2-1-ok
      *> source-format: fixed
      *>---
      *> §2014:13.4.4.2 SR1 (File description entry). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2636 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Draft witness for 2014-SR-13.4.4.2-1: FD F9 has no SELECT; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DFDF1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
<<     FD F9.
       01 F9-REC PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.

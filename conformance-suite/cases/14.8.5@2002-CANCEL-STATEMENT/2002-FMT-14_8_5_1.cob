      *>--- conformance-case
      *> id: 2002-FMT-14_8_5_1
      *> rules: [2002-FMT-14.8.5.1, 2014-FMT-14.9.5.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.1 (CANCEL statement). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "INNERP".
           CANCEL.
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.

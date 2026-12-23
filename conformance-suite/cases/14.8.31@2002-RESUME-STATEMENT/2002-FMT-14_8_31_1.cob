      *>--- conformance-case
      *> id: 2002-FMT-14_8_31_1
      *> rules: [2002-FMT-14.8.31.1, 2014-FMT-14.9.31.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.31.1 (RESUME statement). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESTEST.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       ERR-PARA.
           RESUME AT NEXT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.

      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p5
      *> rules: [2002-GR-8.6.2-p5, GR-8.6.3-p5, 2014-GR-8.6.2-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.2 p5 (Scope and life cycle of data). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL2404 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSEXT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LS-ITEM PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.

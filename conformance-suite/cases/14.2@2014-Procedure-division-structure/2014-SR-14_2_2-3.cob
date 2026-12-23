      *>--- conformance-case
      *> id: 2014-SR-14_2_2-3
      *> rules: [2014-SR-14.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.2 SR3 (Procedure division structure). A refusal: the
      *> rule forbids line 4 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1507 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.2.2-3: a function prototype definition without
      *> RETURNING is refused
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S44NORP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN.
       END FUNCTION S44NORP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44V3P.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S44V3P.

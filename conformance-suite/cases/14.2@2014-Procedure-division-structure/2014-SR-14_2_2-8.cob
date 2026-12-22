      *>--- conformance-case
      *> id: 2014-SR-14_2_2-8
      *> rules: [2014-SR-14.2.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.2 SR8 (Procedure division structure). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0858 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.2.2-8: RAISING a class the REPOSITORY
      *> paragraph does not specify is refused
       IDENTIFICATION DIVISION.
       CLASS-ID. S44C.
       END CLASS S44C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44SR8.
       PROCEDURE DIVISION RAISING S44C.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S44SR8.

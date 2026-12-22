      *>--- conformance-case
      *> id: 2014-SR-14_2_2-9
      *> rules: [2014-SR-14.2.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.2 SR9 (Procedure division structure). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0858 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.2.2-9: RAISING an interface the REPOSITORY
      *> paragraph does not specify is refused
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S44I.
       END INTERFACE S44I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44SR9.
       PROCEDURE DIVISION RAISING S44I.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S44SR9.

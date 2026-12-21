      *>--- conformance-case
      *> id: 2002-GR-15_1-3-2
      *> rules: [2002-GR-15.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A national function is of class national, so it is a legal
      *> argument-1 of DISPLAY-OF (15.21.2 AR1: class national); an
      *> alphanumeric function is not (control: UPPER-CASE refused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN2.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("ABC"))
           STOP RUN.

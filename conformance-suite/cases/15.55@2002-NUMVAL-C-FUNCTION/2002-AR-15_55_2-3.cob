      *>--- conformance-case
      *> id: 2002-AR-15_55_2-3
      *> rules: [2002-AR-15.55.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.2 AR3 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(3).99.
       PROCEDURE DIVISION.
           COMPUTE WS-R =
               FUNCTION NUMVAL-C("usd123.45" "USD" ANYCASE)
           DISPLAY WS-R
           COMPUTE WS-R =
               FUNCTION NUMVAL-C("USD67.00" "USD")
           DISPLAY WS-R
           STOP RUN.

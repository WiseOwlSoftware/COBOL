      *>--- conformance-case
      *> id: SR-13_18_60_3-15
      *> rules: [SR-13.18.60.3-15, 2014-FMT-13.18.60.1,
      *>    2014-SR-13.18.60.2-15]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR15 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJREF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OREF TO NULL
           IF OREF = NULL
               DISPLAY "OREF IS NULL"
           ELSE
               DISPLAY "OREF NOT NULL"
           END-IF
           STOP RUN.

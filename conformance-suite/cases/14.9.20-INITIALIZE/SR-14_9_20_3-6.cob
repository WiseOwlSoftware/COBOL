      *>--- conformance-case
      *> id: SR-14_9_20_3-6
      *> rules: [SR-14.9.20.3-6, 2014-FMT-14.9.19.1,
      *>    2014-SR-14.9.19.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR6 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(3) VALUE "ABC".
          05 N PIC 9(3) VALUE 123.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           INITIALIZE REC REPLACING ALPHANUMERIC DATA BY "Z"
                                    NUMERIC DATA BY 7.
           DISPLAY "[" A "]".
           MOVE N TO N-E
           DISPLAY N-E.
           STOP RUN.

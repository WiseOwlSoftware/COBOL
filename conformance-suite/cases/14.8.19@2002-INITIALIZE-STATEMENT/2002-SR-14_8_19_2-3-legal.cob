      *>--- conformance-case
      *> id: 2002-SR-14_8_19_2-3-legal
      *> rules: [2002-SR-14.8.19.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.2 SR3 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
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
       01 SRC PIC X(2) VALUE "PQ".
       01 REC2.
          05 B PIC X(4) VALUE "WXYZ".
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           INITIALIZE REC REPLACING ALPHANUMERIC DATA BY "XY"
                                    NUMERIC DATA BY 42.
           DISPLAY "[" A "]".
           MOVE N TO N-E
           DISPLAY N-E.
           INITIALIZE REC2 REPLACING ALPHANUMERIC DATA BY SRC.
           DISPLAY "[" B "]".
           STOP RUN.

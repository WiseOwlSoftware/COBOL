      *>--- conformance-case
      *> id: SR-14_9_25_3-5
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.25.3 SR5 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM      PIC 9(3) VALUE 123.
       01  WS-EDIT     PIC 9.99.
       01  WS-ALPHA    PIC X(5).
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           MOVE ZEROS TO WS-EDIT
           DISPLAY WS-EDIT
           MOVE ALL "12" TO WS-ALPHA
           DISPLAY WS-ALPHA
           STOP RUN.

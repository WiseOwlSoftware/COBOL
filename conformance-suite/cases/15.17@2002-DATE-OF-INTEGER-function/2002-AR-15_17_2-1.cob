      *>--- conformance-case
      *> id: 2002-AR-15_17_2-1
      *> rules: [2002-AR-15.17.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.17.2 AR1 (DATE-OF-INTEGER function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE    PIC 9(8).
       01 WS-INT     PIC 9(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION DATE-OF-INTEGER(1) TO WS-DATE
           DISPLAY WS-DATE
           MOVE FUNCTION DATE-OF-INTEGER(365) TO WS-DATE
           DISPLAY WS-DATE
           MOVE FUNCTION DATE-OF-INTEGER(366) TO WS-DATE
           DISPLAY WS-DATE
           MOVE FUNCTION INTEGER-OF-DATE(99991231) TO WS-INT
           DISPLAY WS-INT
           MOVE FUNCTION DATE-OF-INTEGER(3067671) TO WS-DATE
           DISPLAY WS-DATE
           STOP RUN.

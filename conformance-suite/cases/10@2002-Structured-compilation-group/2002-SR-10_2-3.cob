      *>--- conformance-case
      *> id: 2002-SR-10_2-3
      *> rules: [2002-SR-10.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR3 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> test DISPLAYs WS-N, an unedited numeric item (PIC 9(3)), which
      *> the portability rules forbid. Its device form is the
      *> implementor's choice under 14.9.11.4 GR 1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-N PIC 9(3) VALUE 42.
       01 WS-E PIC 999.99.
       PROCEDURE DIVISION.
           MOVE WS-N TO WS-E
           DISPLAY WS-A
           DISPLAY WS-E
           STOP RUN.
       END PROGRAM SCG3.

      *>--- conformance-case
      *> id: 2002-RV-15_24-p2-legal
      *> rules: [2002-RV-15.24-p2, 2014-RV-15.6-T22.20,
      *>    2014-RV-15.26-p2, 2002-RV-15.24-p1, 2002-RV-15.5-T22.19]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.24 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> §15.24 p2: "The type of the function is national." This governs
      *> EXCEPTION-FILE-N, which the test never references; it uses only
      *> NATIONAL-OF and DISPLAY-OF; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(40) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N)
             TO WS-X
           DISPLAY "OK"
           STOP RUN.

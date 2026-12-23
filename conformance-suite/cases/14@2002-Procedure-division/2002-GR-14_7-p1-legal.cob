      *>--- conformance-case
      *> id: 2002-GR-14_7-p1-legal
      *> rules: [2002-GR-14.7-p1, 2014-GR-14.8-p1, 2014-SR-14.8.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.7 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Suite
      *> portability rule: never DISPLAY an unedited numeric item. WS-R
      *> is PIC 9(4), and 14.9.11.4 GR 1 leaves its displayed form to
      *> the implementor; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRIPLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-IN  PIC 9(4).
       01 LK-OUT PIC 9(4).
       PROCEDURE DIVISION USING LK-IN RETURNING LK-OUT.
           COMPUTE LK-OUT = LK-IN * 3
           GOBACK.
       END FUNCTION TRIPLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRIPLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 14.
       01 WS-R PIC 9(4) VALUE ZERO.
       01 WS-X PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION TRIPLER (WS-N) TO WS-R
           MOVE WS-R TO WS-X
           DISPLAY WS-X
           STOP RUN.
       END PROGRAM MAINP.

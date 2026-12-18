      *>--- conformance-case
      *> id: 2002-RV-15_27-p2-legal
      *> rules: [2002-RV-15.27-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.27 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-STATUS TO W
           DISPLAY "[" W "]"
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "ALNUM SPACES"
           ELSE
               DISPLAY "NOT SPACES"
           END-IF
           STRING "X" DELIMITED BY SIZE
                  FUNCTION EXCEPTION-STATUS DELIMITED BY SPACE
                  "Y" DELIMITED BY SIZE
                  INTO W
           END-STRING
           DISPLAY "[" W "]"
           STOP RUN.

      *>--- conformance-case
      *> id: 2002-RV-15_21-p2-legal
      *> rules: [2002-RV-15.21-p2, 2014-RV-15.23-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.21 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> §15.21 is DISPLAY-OF (15.13 CHAR ... 15.20 DAY-TO-YYYYDDD,
      *> 15.21, 15.22 E); 'The type of the function is alphanumeric.'
      *> The test uses EXCEPTION-STATEMENT (15.27); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALFNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(2) USAGE NATIONAL.
       01 WS-OUT PIC X(4) VALUE ALL "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO WS-N
           STRING "[" FUNCTION DISPLAY-OF (WS-N) "]"
               DELIMITED BY SIZE INTO WS-OUT
           END-STRING
           DISPLAY WS-OUT
           IF FUNCTION DISPLAY-OF (WS-N) (2:1) = "B"
               DISPLAY "SECOND CHARACTER B"
           ELSE
               DISPLAY "SECOND CHARACTER WRONG"
           END-IF
           STOP RUN.

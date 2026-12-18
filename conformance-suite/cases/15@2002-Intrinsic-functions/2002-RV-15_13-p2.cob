      *>--- conformance-case
      *> id: 2002-RV-15_13-p2
      *> rules: [2002-RV-15.13-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.13 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CHAR(FUNCTION ORD("B"))(1:1) TO WS-C
           DISPLAY WS-C
           IF FUNCTION CHAR(FUNCTION ORD("B")) = "B"
               DISPLAY "ALNUM COMPARE OK"
           ELSE
               DISPLAY "ALNUM COMPARE BAD"
           END-IF
           STOP RUN.

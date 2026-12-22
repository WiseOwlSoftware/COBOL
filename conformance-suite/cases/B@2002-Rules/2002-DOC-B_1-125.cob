      *>--- conformance-case
      *> id: 2002-DOC-B_1-125
      *> rules: [2002-DOC-B.1-125]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 (Reference format (rightmost character position of
      *> program-text area)). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Its expected outcome rests on
      *> the implementor's determination DOC-A.1-158 (margin R is the
      *> right of position 72), not on the rule alone. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WOX WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
      D    DISPLAY "D-LINE-IN".                                         DISPLAY "PAST-R-D".
           DISPLAY "N-LINE-IN".                                         DISPLAY "PAST-R-N".
       DISPLAY "END"
       STOP RUN.

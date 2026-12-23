      *>--- conformance-case
      *> id: 2002-SR-8_7_3-p1-legal
      *> rules: [2002-SR-8.7.3-p1, 2014-SR-8.7.3-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.3 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(6) VALUE "AB" & "CDEF".
       PROCEDURE DIVISION.
           DISPLAY WS-X.
           DISPLAY "12" & "34" & "5".
           STOP RUN.

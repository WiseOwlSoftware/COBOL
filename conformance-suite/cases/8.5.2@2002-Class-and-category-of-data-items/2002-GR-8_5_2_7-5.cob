      *>--- conformance-case
      *> id: 2002-GR-8_5_2_7-5
      *> rules: [2002-GR-8.5.2.7-5, 2014-GR-8.5.2.8-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.7 GR5 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       PROCEDURE DIVISION.
           IF FUNCTION NATIONAL-OF("ABC") = N"ABC"
               DISPLAY "ABC"
           ELSE
               DISPLAY "NOT ABC"
           END-IF.
           STOP RUN.

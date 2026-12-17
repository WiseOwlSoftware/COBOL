      *>--- conformance-case
      *> id: 2002-GR-8_4_2_10-p1
      *> rules: [2002-GR-8.4.2.10-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.10 p1 (Identifiers). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET PTR TO NULL
           IF PTR = NULL
               DISPLAY "IS NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.

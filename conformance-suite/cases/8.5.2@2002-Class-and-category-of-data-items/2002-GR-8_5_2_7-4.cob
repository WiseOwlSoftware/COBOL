      *>--- conformance-case
      *> id: 2002-GR-8_5_2_7-4
      *> rules: [2002-GR-8.5.2.7-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.7 GR4 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WRONG original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NG GROUP-USAGE NATIONAL.
           05  NF1 PIC N(3).
           05  NF2 PIC N(2).
       PROCEDURE DIVISION.
           MOVE "ABC" TO NG
           IF NF1 = N"ABC"
               DISPLAY "NF1 OK"
           ELSE
               DISPLAY "NF1 BAD"
           END-IF
           IF NF2 = SPACES
               DISPLAY "NF2 OK"
           ELSE
               DISPLAY "NF2 BAD"
           END-IF
           IF FUNCTION LENGTH(NG) = 5
               DISPLAY "LEN OK"
           ELSE
               DISPLAY "LEN BAD"
           END-IF
           STOP RUN.

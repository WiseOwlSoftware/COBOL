      *>--- conformance-case
      *> id: GR-8_5_2_10-3
      *> rules: [GR-8.5.2.10-3, GR-8.5.2.10-p2, GR-8.5.2.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.10 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the WEAK drafts (checked against the 2023
      *> text, §2023:15.50.4 RV2) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           05  F1  PIC N(3).
           05  F2  PIC N(2).
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH (G) = 5
               DISPLAY "LEN OK"
           ELSE
               DISPLAY "LEN BAD"
           END-IF
           MOVE N"AB" TO G
           IF F1 = N"AB "
               DISPLAY "F1 OK"
           ELSE
               DISPLAY "F1 BAD"
           END-IF
           IF F2 = N"  "
               DISPLAY "F2 PADDED"
           ELSE
               DISPLAY "F2 BAD"
           END-IF
           IF G = N"AB"
               DISPLAY "G EQUAL"
           ELSE
               DISPLAY "G NOT EQUAL"
           END-IF
           STOP RUN.

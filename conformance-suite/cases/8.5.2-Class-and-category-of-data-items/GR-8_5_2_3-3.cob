      *>--- conformance-case
      *> id: GR-8_5_2_3-3
      *> rules: [GR-8.5.2.3-3, 2014-GR-8.5.2.2-3, GR-8.5.2.3-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.3 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the API drafts (checked against the 2023
      *> text, §2023:8.5.2.3 GR3) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A  PIC X(3).
           05  B  PIC X(3).
       PROCEDURE DIVISION.
           MOVE "123456" TO G
           IF G IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF
           MOVE "ABCDEF" TO G
           IF G IS ALPHABETIC
               DISPLAY "ALPHABETIC"
           ELSE
               DISPLAY "NOT ALPHABETIC"
           END-IF
           STOP RUN.

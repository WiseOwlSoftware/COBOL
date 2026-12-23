      *>--- conformance-case
      *> id: GR-8_5_2_5-4
      *> rules: [GR-8.5.2.5-4, GR-8.5.2.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.5 GR4 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the API drafts (checked against the 2023
      *> text, §2023:8.5.2.5 GR4) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLAGS   PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 4) TO FLAGS
           DISPLAY FLAGS
           IF FUNCTION BOOLEAN-OF-INTEGER(5, 4) = B"0101"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.

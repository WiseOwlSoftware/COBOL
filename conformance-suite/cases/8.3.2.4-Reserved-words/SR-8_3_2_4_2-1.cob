      *>--- conformance-case
      *> id: SR-8_3_2_4_2-1
      *> rules: [SR-8.3.2.4.2-1, GR-8.3.2.4.1-p2, SR-8.3.2.4.3-p1,
      *>    2014-SR-8.3.1.1.3.1-1, 2014-SR-8.3.1.1.3.2-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.4.2 SR1 (Reserved words). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.2.4.2 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 3.
       01  A-E PIC X.
       PROCEDURE DIVISION.
           IF A GREATER B
               DISPLAY "GREATER"
           END-IF
           MOVE B TO A
           MOVE A TO A-E
           DISPLAY A-E
           STOP RUN.

      *>--- conformance-case
      *> id: GR-14_9_12_4-3
      *> rules: [GR-14.9.12.4-3, 2014-GR-14.9.11.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.4 GR3 (DIVIDE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.12.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 12.
       01 B PIC 99 VALUE 0.
       01 C PIC 99 VALUE 0.
       01 D PIC 99 VALUE 5.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  A-E PIC Z9.
       01  D-E PIC Z9.
       PROCEDURE DIVISION.
           DIVIDE 3 INTO 20 GIVING B ROUNDED
           MOVE B TO B-E
           DISPLAY B-E
           DIVIDE 3 INTO 20 GIVING C
           MOVE C TO C-E
           DISPLAY C-E
           DIVIDE 0 INTO A
               ON SIZE ERROR DISPLAY "SE1"
               NOT ON SIZE ERROR DISPLAY "NSE1"
           END-DIVIDE
           MOVE A TO A-E
           DISPLAY A-E
           DIVIDE 1 INTO 100 GIVING D
               ON SIZE ERROR DISPLAY "SE2"
           END-DIVIDE
           MOVE D TO D-E
           DISPLAY D-E
           DIVIDE 4 INTO A
               ON SIZE ERROR DISPLAY "SE3"
               NOT ON SIZE ERROR DISPLAY "NSE3"
           END-DIVIDE
           MOVE A TO A-E
           DISPLAY A-E
           STOP RUN.

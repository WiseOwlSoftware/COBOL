      *>--- conformance-case
      *> id: GR-14_9_12_4-3
      *> rules: [GR-14.9.12.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           DIVIDE 3 INTO 20 GIVING B ROUNDED
           DISPLAY B
           DIVIDE 3 INTO 20 GIVING C
           DISPLAY C
           DIVIDE 0 INTO A
               ON SIZE ERROR DISPLAY "SE1"
               NOT ON SIZE ERROR DISPLAY "NSE1"
           END-DIVIDE
           DISPLAY A
           DIVIDE 1 INTO 100 GIVING D
               ON SIZE ERROR DISPLAY "SE2"
           END-DIVIDE
           DISPLAY D
           DIVIDE 4 INTO A
               ON SIZE ERROR DISPLAY "SE3"
               NOT ON SIZE ERROR DISPLAY "NSE3"
           END-DIVIDE
           DISPLAY A
           STOP RUN.

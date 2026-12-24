      *>--- conformance-case
      *> id: 2002-GR-14_6_4-4
      *> rules: [2002-GR-14.6.4-4, 2014-DOC-A.4.2-1, 2014-GR-14.7.4-6,
      *>    2014-GR-14.7.4-L2.1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 GR4 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZERR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 0.
       01  X-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE X = 10 ** 999 * 10 / 10 ** 999
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY "X=" X-E
           STOP RUN.

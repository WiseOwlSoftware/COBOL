      *>--- conformance-case
      *> id: GR-14_7_7-1
      *> rules: [GR-14.7.7-1, 2014-FMT-13.18.60.1, 2014-FMT-14.9.2.1,
      *>    2014-GR-14.7.6-1, GR-14.7.7-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 GR1 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:14.7.7
      *> GR1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONV1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V99 VALUE 1.25.
       01 B PIC S999 COMP VALUE 10.
       01 P PIC S99V9 PACKED-DECIMAL VALUE -0.5.
       01 C PIC ZZ9.99.
       01 D PIC ZZ9.9.
       PROCEDURE DIVISION.
           ADD A B GIVING C
           DISPLAY C
           COMPUTE D = A * B + P
           DISPLAY D
           ADD A P GIVING C
           DISPLAY C
           STOP RUN.

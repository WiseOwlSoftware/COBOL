      *>--- conformance-case
      *> id: GR-14_9_2_4-5
      *> rules: [GR-14.9.2.4-5, 2014-GR-14.9.2.3-5, 2014-GR-14.9.2.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.4 GR5 (ADD statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A       PIC 99 VALUE 5.
           05  B       PIC 99 VALUE 7.
           05  C       PIC 99 VALUE 3.
           05  D       PIC 99 VALUE 9.
       01  G2.
           05  A       PIC 99 VALUE 10.
           05  X       PIC 99 VALUE 20.
           05  C       PIC 99 VALUE 30.
           05  B       PIC XX VALUE "ZZ".
       01  A-E1 PIC Z9.
       01  X-E1 PIC Z9.
       01  C-E1 PIC Z9.
       01  A-E2 PIC Z9.
       PROCEDURE DIVISION.
           ADD CORRESPONDING G1 TO G2
           MOVE A OF G2 TO A-E1
           DISPLAY A-E1
           MOVE X OF G2 TO X-E1
           DISPLAY X-E1
           MOVE C OF G2 TO C-E1
           DISPLAY C-E1
           DISPLAY B OF G2
           MOVE A OF G1 TO A-E2
           DISPLAY A-E2
           STOP RUN.

      *>--- conformance-case
      *> id: GR-14_9_2_4-5
      *> rules: [GR-14.9.2.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           ADD CORRESPONDING G1 TO G2
           DISPLAY A OF G2
           DISPLAY X OF G2
           DISPLAY C OF G2
           DISPLAY B OF G2
           DISPLAY A OF G1
           STOP RUN.

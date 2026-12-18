      *>--- conformance-case
      *> id: 2002-SR-14_8_2_2-6-legal
      *> rules: [2002-SR-14.8.2.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR6 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 F-ONE PIC 9(3) VALUE 10.
           05 F-TWO PIC 9(3) VALUE 20.
           05 F-X   PIC 9(3) VALUE 5.
       01 GRP-B.
           05 F-ONE PIC 9(3) VALUE 1.
           05 F-TWO PIC 9(3) VALUE 2.
           05 F-Y   PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           ADD CORRESPONDING GRP-A TO GRP-B
           DISPLAY F-ONE OF GRP-B
           DISPLAY F-TWO OF GRP-B
           DISPLAY F-Y OF GRP-B
           DISPLAY F-X OF GRP-A
           STOP RUN.

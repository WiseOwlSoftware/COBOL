      *>--- conformance-case
      *> id: SR-14_9_2_3-5
      *> rules: [SR-14.9.2.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.2.3 SR5 (ADD statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GA.
           05  FX  PIC 99 VALUE 1.
           05  FY  PIC 99 VALUE 2.
       01  GB.
           05  FX  PIC 99 VALUE 10.
           05  FY  PIC 99 VALUE 20.
           05  FZ  PIC 99 VALUE 30.
       PROCEDURE DIVISION.
           ADD CORR GA TO GB
           DISPLAY FX OF GB " " FY OF GB " " FZ OF GB
           ADD CORRESPONDING GA TO GB
           DISPLAY FX OF GB " " FY OF GB " " FZ OF GB
           STOP RUN.

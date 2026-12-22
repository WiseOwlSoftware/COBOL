      *>--- conformance-case
      *> id: SR-14_9_2_3-5
      *> rules: [SR-14.9.2.3-5, 2014-FMT-14.9.2.1, 2014-SR-14.9.2.2-5,
      *>    2014-SR-14.9.2.2-6]
      *> accept: {from: 2014}
      *> source-format: fixed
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
       01  FX-E1 PIC Z9.
       01  FY-E1 PIC Z9.
       01  FZ-E1 PIC Z9.
       PROCEDURE DIVISION.
           ADD CORR GA TO GB
           MOVE FX OF GB TO FX-E1
           MOVE FY OF GB TO FY-E1
           MOVE FZ OF GB TO FZ-E1
           DISPLAY FX-E1 " " FY-E1 " " FZ-E1
           ADD CORRESPONDING GA TO GB
           MOVE FX OF GB TO FX-E1
           MOVE FY OF GB TO FY-E1
           MOVE FZ OF GB TO FZ-E1
           DISPLAY FX-E1 " " FY-E1 " " FZ-E1
           STOP RUN.

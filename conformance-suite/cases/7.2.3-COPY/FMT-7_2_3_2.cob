      *>--- conformance-case
      *> id: FMT-7_2_3_2
      *> rules: [FMT-7.2.3.2]
      *> accept: {from: 2023}
      *> files: [CPYF2A.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.2 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYF2A REPLACING LEADING ==XX== BY ==AA==
                           TRAILING ==XX== BY ==BB==.
       PROCEDURE DIVISION.
           DISPLAY AA-NAME
           DISPLAY CNT-BB
           STOP RUN.

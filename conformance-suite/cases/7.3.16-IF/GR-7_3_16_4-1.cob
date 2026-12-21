      *>--- conformance-case
      *> id: GR-7_3_16_4-1
      *> rules: [GR-7.3.16.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.16.4 GR1 (IF directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE CV-FLAG AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFREPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-TEXT PIC X(12) VALUE "NOT REPLACED".
       PROCEDURE DIVISION.
           REPLACE ==MSG-TEXT== BY =="REPLACED"==.
       >>IF CV-FLAG = 1
           DISPLAY MSG-TEXT
       >>ELSE
           DISPLAY "ELSE-BRANCH"
       >>END-IF
           STOP RUN.

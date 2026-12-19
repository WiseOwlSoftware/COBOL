      *>--- conformance-case
      *> id: SR-8_3_5-3
      *> rules: [SR-8.3.5-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.5 SR3 (Lexical elements). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.5 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEPPER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 2.
       01 N PIC 9V9 VALUE 0.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = 1
               DISPLAY "A"
           ELSE
               DISPLAY "B".
           DISPLAY "C".
           MOVE 1.5 TO N.
           MOVE N TO E.
           DISPLAY E.
           STOP RUN.

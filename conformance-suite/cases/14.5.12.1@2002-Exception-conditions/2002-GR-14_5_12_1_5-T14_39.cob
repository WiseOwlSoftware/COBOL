      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_39
      *> rules: [2002-GR-14.5.12.1.5-T14.39]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 39 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECLOC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       LOC-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INCOMPATIBLE.
       LOC-ERR-PARA.
           MOVE "Y" TO WS-FLAG.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "NAME ACCEPTED"
           DISPLAY "FLAG=" WS-FLAG
           STOP RUN.

      *>--- conformance-case
      *> id: 2002-GR-8_1_4-p2
      *> rules: [2002-GR-8.1.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.4 p2 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "Z" "Y" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-Y PIC X VALUE "Y".
       01 WS-Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-Z < WS-A
               DISPLAY "Z-BEFORE-A"
           ELSE
               DISPLAY "A-BEFORE-Z"
           END-IF
           IF WS-Z < WS-Y
               DISPLAY "Z-BEFORE-Y"
           ELSE
               DISPLAY "Y-BEFORE-Z"
           END-IF
           IF WS-Y < WS-A
               DISPLAY "Y-BEFORE-A"
           ELSE
               DISPLAY "A-BEFORE-Y"
           END-IF
           STOP RUN.

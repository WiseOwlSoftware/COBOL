      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-5-legal
      *> rules: [2002-SR-A.2.6.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR5 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which feature-name, if any, may mnemonic-name-1 in SEND ...
      *> ADVANCING portably name, and what observable effect must a
      *> conforming compiler give it? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DIGITS-ONLY IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LINE PIC X(5) VALUE "12345".
       01 WS-CNT  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-LINE IS DIGITS-ONLY
               DISPLAY "NO MNEMONIC USED"
           END-IF
           ADD 1 TO WS-CNT
           DISPLAY "COUNT " WS-CNT
           STOP RUN.

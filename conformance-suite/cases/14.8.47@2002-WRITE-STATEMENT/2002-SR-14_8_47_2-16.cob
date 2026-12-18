      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-16
      *> rules: [2002-SR-14.8.47.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR16 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which feature-names (e.g. C01) must a 2002 implementor
      *> provide for WRITE ADVANCING mnemonic-name, and what observable
      *> positioning must each give? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTMNEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-OF-FORM.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "WRTMNEM.OUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "HEADING LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING TOP-OF-FORM
           DISPLAY "WRITE1 " WS-STAT
           MOVE "DETAIL LINE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING TOP-OF-FORM
           DISPLAY "WRITE2 " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "CLOSE " WS-STAT
           STOP RUN.

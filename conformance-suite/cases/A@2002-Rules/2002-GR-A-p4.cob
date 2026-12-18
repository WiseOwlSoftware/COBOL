      *>--- conformance-case
      *> id: 2002-GR-A-p4
      *> rules: [2002-GR-A-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p4 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MESSAGE-TEXT PIC X(5) VALUE "HELLO".
       01 SEGMENT-NO   PIC 9 VALUE 1.
       01 TERMINAL-ID  PIC X(4) VALUE "T001".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO SEGMENT-NO
           DISPLAY MESSAGE-TEXT
           DISPLAY SEGMENT-NO
           DISPLAY TERMINAL-ID
           DISPLAY "SEND"
           STOP RUN.

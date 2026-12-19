      *>--- conformance-case
      *> id: 2002-GR-A-p4
      *> rules: [2002-GR-A-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p4 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Portability rule: never
      *> DISPLAY an unedited numeric item. SEGMENT-NO PIC 9 is DISPLAYed
      *> directly, and 14.9.11.4 GR1 leaves its device form to the
      *> implementor; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MESSAGE-TEXT PIC X(5) VALUE "HELLO".
       01 SEGMENT-NO   PIC 9 VALUE 1.
       01 SEGMENT-ED   PIC Z9.
       01 TERMINAL-ID  PIC X(4) VALUE "T001".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO SEGMENT-NO
           MOVE SEGMENT-NO TO SEGMENT-ED
           DISPLAY MESSAGE-TEXT
           DISPLAY SEGMENT-ED
           DISPLAY TERMINAL-ID
           DISPLAY "SEND"
           STOP RUN.

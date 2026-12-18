      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-3
      *> rules: [2002-GR-14.8.1.3-3]
      *> accept: [2002]
      *> stdin: 2002-GR-14_8_1_3-3.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR3 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With no input supplied, which hardware device is the
      *> default for ACCEPT, can it transfer exactly 1 character, and
      *> what data does it deliver, so that the stored value can be
      *> shown? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCGR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM      PIC X(1) VALUE "Z".
       01  WS-LEN       PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-ITEM
           MOVE FUNCTION LENGTH (WS-ITEM) TO WS-LEN
           DISPLAY "LENGTH " WS-LEN
           DISPLAY "ACCEPT DONE"
           STOP RUN.

      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-5
      *> rules: [2002-GR-14.8.38.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.3 GR5 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How, if at all, does the value of
      *> identifier-1/literal-1 passed to the operating system become
      *> observable (e.g. as the process exit code), and with what
      *> mapping of a PIC 9(4) value 0000? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE STOP"
           MOVE 0 TO WS-CODE
           DISPLAY "STATUS " WS-CODE
           STOP RUN WITH NORMAL STATUS WS-CODE.
           DISPLAY "AFTER STOP".

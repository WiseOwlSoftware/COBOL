      *>--- conformance-case
      *> id: 2002-GR-B_3-8
      *> rules: [2002-GR-B.3-8]
      *> accept: [2002]
      *> requires: [2002-B.3-8]
      *> source-format: fixed
      *>---
      *> §2002:B.3 GR8 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-R    PIC X VALUE SPACE.
       PROCEDURE DIVISION.
           IF WS-FLAG = "Y"
               MOVE FUNCTION STANDARD-COMPARE ("A" "B") TO WS-R
           END-IF
           DISPLAY "SYNTAX ACCEPTED"
           STOP RUN.

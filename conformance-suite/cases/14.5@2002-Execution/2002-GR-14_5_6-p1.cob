      *>--- conformance-case
      *> id: 2002-GR-14_5_6-p1
      *> rules: [2002-GR-14.5.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 p1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCID2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "XYZ".
       01 WS-B PIC X(3) VALUE "XYZ".
       01 WS-RESULT PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-COMPARE(WS-A WS-B) TO WS-RESULT
           DISPLAY "RESULT=" WS-RESULT
           STOP RUN.

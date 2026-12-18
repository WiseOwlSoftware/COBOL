      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p6
      *> rules: [2002-GR-14.5.12.1-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1 p6 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-IMP CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO WS-N
           DISPLAY "N=" WS-N
           DISPLAY "DONE"
           STOP RUN.

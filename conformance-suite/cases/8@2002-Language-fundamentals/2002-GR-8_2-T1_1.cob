      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_1
      *> rules: [2002-GR-8.2-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 1 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: LC_COLLATE | Collating sequence. The test
      *> compares only values equal after space padding; no locale is
      *> used, so its output does not depend on LC_COLLATE; what the
      *> text leaves to the implementor, which this test does not show:
      *> 8.2 p6: 'The implementor shall specify the manner in which the
      *> user default locale is defined'. The content of the LC_COLLATE
      *> category, and so any ordering it imposes, is left open. Only
      *> acceptance of the form is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "AB".
       01 WS-B PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           DISPLAY "LC-COLLATE-SET"
           IF WS-A = WS-B
               DISPLAY "PAD-EQUAL"
           ELSE
               DISPLAY "PAD-UNEQUAL"
           END-IF
           STOP RUN.

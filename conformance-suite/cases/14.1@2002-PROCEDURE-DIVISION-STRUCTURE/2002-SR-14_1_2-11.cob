      *>--- conformance-case
      *> id: 2002-SR-14_1_2-11
      *> rules: [2002-SR-14.1.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR11 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICALC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ADD-ONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
       END METHOD ADD-ONE.
       END INTERFACE ICALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 41.
       PROCEDURE DIVISION.
           ADD 1 TO W
           DISPLAY "PROTOTYPE OK"
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.

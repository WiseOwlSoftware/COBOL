      *>--- conformance-case
      *> id: 2002-GR-14_5_4-1
      *> rules: [2002-GR-14.5.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.4 GR1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: never DISPLAY an unedited numeric item; DISPLAY N shows
      *> PIC 9(3) directly, and its device form is the implementor's
      *> (14.9.11.4 GR1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 40.
       01 N-E PIC ZZ9.
       01 A PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO USER-DEFAULT
           ADD 2 TO N
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY A(2:3)
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "DONE"
           STOP RUN.

      *>--- conformance-case
      *> id: 2002-GR-14_5_4-1
      *> rules: [2002-GR-14.5.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.4 GR1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Under 14.5.4 GR1, how is the locale named by USER-DEFAULT or
      *> SYSTEM-DEFAULT identified at runtime, and does any DISPLAYed
      *> result follow from it that is not implementor-defined? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 40.
       01 A PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO USER-DEFAULT
           ADD 2 TO N
           DISPLAY N
           DISPLAY A(2:3)
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "DONE"
           STOP RUN.

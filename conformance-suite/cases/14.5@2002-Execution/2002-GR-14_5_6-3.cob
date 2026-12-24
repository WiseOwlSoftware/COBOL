      *>--- conformance-case
      *> id: 2002-GR-14_5_6-3
      *> rules: [2002-GR-14.5.6-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 standard guarantee any two locales, such as
      *> USER-DEFAULT and SYSTEM-DEFAULT, that differ in LC_TIME, so
      *> that a program can observe which categories a SET LOCALE
      *> switched? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-DATE-1        PIC X(80).
       01  W-DATE-2        PIC X(80).
       01  W-DATE-3        PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE ("20020101") TO W-DATE-1
           SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
           MOVE FUNCTION LOCALE-DATE ("20020101") TO W-DATE-2
           IF W-DATE-1 = W-DATE-2
               DISPLAY "LC_TIME UNCHANGED"
           ELSE
               DISPLAY "LC_TIME CHANGED"
           END-IF
           SET LOCALE LC_TIME TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE ("20020101") TO W-DATE-3
           IF W-DATE-1 = W-DATE-3
               DISPLAY "LC_TIME USER-DEFAULT AGAIN"
           ELSE
               DISPLAY "LC_TIME DIFFERS"
           END-IF
           STOP RUN.

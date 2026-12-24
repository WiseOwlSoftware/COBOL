      *>--- conformance-case
      *> id: 2002-GR-14_5_6-4
      *> rules: [2002-GR-14.5.6-4]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR4 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: an
      *> alphabet-name in PROGRAM COLLATING SEQUENCE associated with a
      *> locale: category LC_COLLATE in the associated locale is used
      *> for comparisons and ordering; what the text leaves to the
      *> implementor, which this test does not show: LOCALE with no
      *> locale-name names the current locale, which at activation is
      *> "the user default locale" (14.5.6 GR1). That locale's
      *> LC_COLLATE, and so any order of different values, is set by the
      *> environment and the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(5) VALUE "HELLO".
       01  W-B PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-A = W-B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF W-A < W-B
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF W-A > W-B
               DISPLAY "GREATER"
           ELSE
               DISPLAY "NOT GREATER"
           END-IF
           STOP RUN.

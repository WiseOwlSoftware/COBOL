      *>--- conformance-case
      *> id: 2002-SR-8_4_5_8-p1
      *> rules: [2002-SR-8.4.5.8-p1, 2014-SR-8.4.5.8-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.8 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Per
      *> 8.4.5.8 a compilation-variable-name may be referenced in a
      *> constant entry; the 2002 constant entry names it as FROM
      *> compilation-variable-name-1, not AS (AS takes literal-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE MYSTR AS "ABC"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCOPECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KSTR-X PIC X(3).
       01 KSTR CONSTANT FROM MYSTR.
       PROCEDURE DIVISION.
           MOVE KSTR TO KSTR-X
           DISPLAY KSTR-X
       >>IF MYSTR = "ABC"
           DISPLAY "DIRECTIVE SEES ABC"
       >>ELSE
           DISPLAY "DIRECTIVE WRONG"
       >>END-IF
           STOP RUN.

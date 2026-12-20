      *>--- conformance-case
      *> id: 2002-SR-13_9_2-6-legal
      *> rules: [2002-SR-13.9.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR6 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR6:
      *> neither literal-1 nor the literals of arithmetic-expression-1
      *> shall be figurative; "ABC" and 2 + 3 obey it, but DISPLAY W-NUM
      *> shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONST1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-TEXT CONSTANT AS "ABC".
       01 C-SUM CONSTANT AS 2 + 3.
       01 W-NUM PIC -(5)9.
       PROCEDURE DIVISION.
           DISPLAY C-TEXT
           MOVE C-SUM TO W-NUM
           DISPLAY W-NUM
           STOP RUN.

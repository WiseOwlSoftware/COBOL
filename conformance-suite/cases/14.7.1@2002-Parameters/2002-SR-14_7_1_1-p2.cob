      *>--- conformance-case
      *> id: 2002-SR-14_7_1_1-p2
      *> rules: [2002-SR-14.7.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.1 p2 (Parameters). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does 2002 CALL format 1 (no program-prototype) admit a
      *> strongly-typed group item argument BY REFERENCE? If only a
      *> prototype CALL does, how may a TYPEDEF be shared so both units
      *> hold the same type? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT-TYPE TYPEDEF STRONG GLOBAL.
          05 PT-X PIC 9(3).
          05 PT-Y PIC 9(3).
       01 MY-PT TYPE PT-TYPE.
       PROCEDURE DIVISION.
           MOVE 3 TO PT-X OF MY-PT
           MOVE 4 TO PT-Y OF MY-PT
           CALL "SWAPPT" USING MY-PT
           DISPLAY PT-X OF MY-PT
           DISPLAY PT-Y OF MY-PT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWAPPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TMP PIC 9(3).
       LINKAGE SECTION.
       01 LP TYPE PT-TYPE.
       PROCEDURE DIVISION USING LP.
           MOVE PT-X OF LP TO TMP
           MOVE PT-Y OF LP TO PT-X OF LP
           MOVE TMP TO PT-Y OF LP
           EXIT PROGRAM.
       END PROGRAM SWAPPT.
       END PROGRAM MAINPROG.

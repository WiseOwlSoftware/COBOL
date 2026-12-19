      *>--- conformance-case
      *> id: 2002-GR-14_5_12_2-p1
      *> rules: [2002-GR-14.5.12.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.2 p1 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Valid content gives a defined result: "Incompatible data exists
      *> when the content of a sending operand is not valid only in the
      *> following cases". N holds valid 015, so ADD gives 15; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INCOMPAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 10 TO N
           MOVE N TO E
           DISPLAY E
           IF N = 15
               DISPLAY "VALID"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.

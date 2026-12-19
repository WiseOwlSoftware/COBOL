      *>--- conformance-case
      *> id: 2002-SR-8_8_4_2_4-p2
      *> rules: [2002-SR-8.8.4.2.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4 p2 (Complex conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBREV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99.
       01  A-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO A
           PERFORM CHK
           MOVE 9 TO A
           PERFORM CHK
           MOVE 5 TO A
           PERFORM CHK
           STOP RUN.
       CHK.
           IF A = 1 OR 2 OR > 8
               MOVE A TO A-E
               DISPLAY "A=" A-E " TRUE"
           ELSE
               MOVE A TO A-E
               DISPLAY "A=" A-E " FALSE"
           END-IF.

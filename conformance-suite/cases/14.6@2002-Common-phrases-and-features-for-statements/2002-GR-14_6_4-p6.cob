      *>--- conformance-case
      *> id: 2002-GR-14_6_4-p6
      *> rules: [2002-GR-14.6.4-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.4 p6 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SZT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 10.
       01 F PIC X VALUE "N".
       01  A-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 5 TO A
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
                                 MOVE "Y" TO F
           END-ADD
           MOVE A TO A-E
           DISPLAY "A=" A-E " F=" F
           ADD 1 TO A
               ON SIZE ERROR DISPLAY "SIZE ERROR 2"
               NOT ON SIZE ERROR GO TO P2
           END-ADD
           DISPLAY "NOT REACHED"
           STOP RUN.
       P2.
           MOVE A TO A-E
           DISPLAY "P2 A=" A-E
           STOP RUN.

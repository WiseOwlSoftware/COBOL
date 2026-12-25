      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-19
      *> rules: [2002-SR-14.8.35.2-19, 2014-SR-14.9.35.2-19,
      *>    2002-FMT-14.8.35.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR19 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR19: if identifier-5 references a restricted data-pointer,
      *> identifier-6 shall be NULL or reference a data-pointer
      *> restricted to the same type; ADDRESS OF MY-REC is neither; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF.
          05 T-VAL PIC X(5).
       01 T-PTR TYPEDEF USAGE POINTER TO T-REC.
       01 P1 TYPE T-PTR.
       01 P2 TYPE T-PTR.
       01 L-REC TYPE T-REC BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO NULL
           SET P2 TO P1
           IF P2 = NULL
               DISPLAY "P2 NULL"
           ELSE
               DISPLAY "P2 SET"
           END-IF
           SET ADDRESS OF L-REC TO P2
           IF ADDRESS OF L-REC = NULL
               DISPLAY "L-REC NULL"
           ELSE
               DISPLAY "L-REC SET"
           END-IF
           ALLOCATE L-REC
           IF ADDRESS OF L-REC = NULL
               DISPLAY "NOT ALLOCATED"
           ELSE
               DISPLAY "ALLOCATED"
           END-IF
           SET ADDRESS L-REC TO P2
           IF ADDRESS OF L-REC = NULL
               DISPLAY "L-REC NULL, WITHOUT OF"
           ELSE
               DISPLAY "L-REC SET, WITHOUT OF"
           END-IF
           STOP RUN.

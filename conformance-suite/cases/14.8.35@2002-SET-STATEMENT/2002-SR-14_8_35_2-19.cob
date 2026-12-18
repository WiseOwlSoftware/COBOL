      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-19
      *> rules: [2002-SR-14.8.35.2-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR19 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF.
          05 T-VAL PIC X(5).
       01 T-PTR TYPEDEF USAGE POINTER TO T-REC.
       01 MY-REC TYPE T-REC.
       01 P1 TYPE T-PTR.
       01 P2 TYPE T-PTR.
       LINKAGE SECTION.
       01 L-REC TYPE T-REC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO T-VAL OF MY-REC
           SET P1 TO ADDRESS OF MY-REC
           SET P2 TO P1
           SET ADDRESS OF L-REC TO P2
           DISPLAY T-VAL OF L-REC
           MOVE "WORLD" TO T-VAL OF L-REC
           DISPLAY T-VAL OF MY-REC
           SET P2 TO NULL
           IF P2 = NULL
               DISPLAY "NULL OK"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.

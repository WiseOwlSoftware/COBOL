      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-23
      *> rules: [2002-SR-14.8.35.2-23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR23 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: SR23
      *> governs identifier-9 of Format 9 (SET identifier-9 UP/DOWN BY
      *> arithmetic-expression-3); the test never executes data-pointer
      *> arithmetic, so its output does not depend on SR23; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X      PIC X(5) VALUE "HELLO".
       01 P0        USAGE POINTER.
       01 P1        USAGE POINTER.
       01 B-ITEM    PIC X(5) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P0 TO ADDRESS OF WS-X
           SET P1 TO P0
           SET P1 UP BY 1
           IF P1 = P0
               DISPLAY "NOT MOVED"
           ELSE
               DISPLAY "MOVED"
           END-IF
           SET P1 DOWN BY 1
           IF P1 = P0
               DISPLAY "BACK"
           ELSE
               DISPLAY "NOT BACK"
           END-IF
           SET ADDRESS OF B-ITEM TO P1
           DISPLAY B-ITEM
           STOP RUN.

      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_77
      *> rules: [2002-GR-14.5.12.1.5-T14.77]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 77 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRUPDN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(4) VALUE "AAAA".
          05 B PIC X(4) VALUE "BBBB".
          05 C PIC X(4) VALUE "CCCC".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 X PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF A
           SET P1 UP BY 4
           SET P2 TO ADDRESS OF B
           IF P1 = P2
               DISPLAY "UP EQUAL"
           ELSE
               DISPLAY "UP NOT EQUAL"
           END-IF
           SET ADDRESS OF X TO P1
           DISPLAY X
           SET P1 UP BY 4
           SET ADDRESS OF X TO P1
           DISPLAY X
           SET P1 DOWN BY 8
           SET P2 TO ADDRESS OF A
           IF P1 = P2
               DISPLAY "DOWN EQUAL"
           ELSE
               DISPLAY "DOWN NOT EQUAL"
           END-IF
           SET ADDRESS OF X TO P1
           DISPLAY X
           STOP RUN.

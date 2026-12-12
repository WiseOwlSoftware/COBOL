      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf38_04
      *> rules: [1989-AR-A.2.18.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.18.3 AR1 - argument-1 of class numeric: a signed
      *> DISPLAY item, a COMPUTATIONAL item, a numeric literal and an
      *> arithmetic expression (§1989:A.2.2 numeric argument) are each
      *> accepted and give the integer portion (§1989:A.2.18.4 RV1,
      *> §1989:A.2.18.4 RV2, §1989:A.2.18.4 RV3).
      *> A refusal of any numeric form or a wrong value fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3804.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P           PIC S9V9    VALUE +1.5.
       01  N           PIC S9V9    VALUE -1.5.
       01  C           PIC S9(4)   COMP VALUE +42.
       01  R           PIC S9(3).
       01  E           PIC -999.
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R = FUNCTION INTEGER-PART (P).
           MOVE R TO E.
           DISPLAY "IP(+1.5)    " E.
           COMPUTE R = FUNCTION INTEGER-PART (N).
           MOVE R TO E.
           DISPLAY "IP(-1.5)    " E.
           COMPUTE R = FUNCTION INTEGER-PART (C).
           MOVE R TO E.
           DISPLAY "IP(COMP 42) " E.
           COMPUTE R = FUNCTION INTEGER-PART (-7.9).
           MOVE R TO E.
           DISPLAY "IP(-7.9)    " E.
           COMPUTE R = FUNCTION INTEGER-PART (P + 2.25).
           MOVE R TO E.
           DISPLAY "IP(P+2.25)  " E.
           COMPUTE R = FUNCTION INTEGER-PART (0).
           MOVE R TO E.
           DISPLAY "IP(0)       " E.
           EXIT PROGRAM.
       END PROGRAM G85BF3804.
      *>--- test
      *> id: 1989-GR-A_2_18_1-p1
      *> rules: [1989-GR-A.2.18.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.18.1 p1 (THE INTEGER-PART FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe integer-part-85: INTEGER-PART value; type integer (accepted where an integer argument is required)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PINTEGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           COMPUTE I = FUNCTION INTEGER-PART(-1.5).
           IF I = -1
               DISPLAY "OK   INTEGER-PART value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-PART value 1"
           END-IF.
           COMPUTE I = FUNCTION INTEGER-PART(1.5).
           IF I = 1
               DISPLAY "OK   INTEGER-PART value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-PART value 2"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER-PART(-9.9) 7).
           IF I = 5
               DISPLAY "OK   INTEGER-PART is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER-PART is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PINTEGE.

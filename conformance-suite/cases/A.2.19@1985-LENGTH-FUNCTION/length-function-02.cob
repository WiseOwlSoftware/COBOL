      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-FMT-A_2_19_2
      *> rules: [1989-FMT-A.2.19.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.19.2 (THE LENGTH FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LENTST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-ITEM    PIC X(5)  VALUE "ABCDE".
000600 01  WS-GROUP.
000700     05  WS-G1  PIC X(3).
000800     05  WS-G2  PIC 9(4).
000900 01  WS-LEN     PIC 9(3).
       01  WS-LEN-E PIC ZZ9.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     COMPUTE WS-LEN = FUNCTION LENGTH (WS-ITEM).
           MOVE WS-LEN TO WS-LEN-E
001300     DISPLAY WS-LEN-E.
001400     COMPUTE WS-LEN = FUNCTION LENGTH (WS-GROUP).
           MOVE WS-LEN TO WS-LEN-E
001500     DISPLAY WS-LEN-E.
001600     COMPUTE WS-LEN = FUNCTION LENGTH ("HELLO WORLD").
           MOVE WS-LEN TO WS-LEN-E
001700     DISPLAY WS-LEN-E.
001800     EXIT PROGRAM.
       END PROGRAM LENTST.
      *>--- test
      *> id: 1989-GR-A_2_19_1-p1
      *> rules: [1989-GR-A.2.19.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.19.1 p1 (THE LENGTH FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe length-85: LENGTH value; type integer (accepted where an integer argument is required)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLENGTH.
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
           COMPUTE I = FUNCTION LENGTH(X).
           IF I = 30
               DISPLAY "OK   LENGTH value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LENGTH value 1"
           END-IF.
           COMPUTE I = FUNCTION LENGTH("ABCD").
           IF I = 4
               DISPLAY "OK   LENGTH value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LENGTH value 2"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION LENGTH(R) 7).
           IF I = 0
               DISPLAY "OK   LENGTH is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LENGTH is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PLENGTH.
      *>--- test
      *> id: g85_bf05_04
      *> rules: [1989-RV-A.2.19.4-1]
      *> accept: [85]
      *>---
      * §1989:A.2.19.4 RV1 - "the value returned is an integer equal to
      *    the length of argument-1 in character positions", for each
      *    branch:
      * L1 nonnumeric literal "ABCDE": 5.
      * L2 elementary PIC X(7): 7. L3 PIC S9(4)V99 (sign not separate, V
      *    not counted): 6. L4 the same with SIGN LEADING SEPARATE: 7.
      * L5 numeric edited ZZ9.99: 6. L6 a table element PIC X(4): 4.
      * L7 a group without a variable occurrence item, 3 + 4 + 6 = 13.
      * L8 the fixed table group, 3 x 4 = 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0504.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X7              PIC X(7).
       01  S6              PIC S9(4)V99.
       01  SS              PIC S9(4)V99 SIGN LEADING SEPARATE.
       01  ED              PIC ZZ9.99.
       01  T-TBL.
           02  T           PIC X(4) OCCURS 3 TIMES.
       01  G.
           02  GA          PIC X(3).
           02  GB          PIC 9(4).
           02  GC          PIC ZZ9.99.
       01  N3              PIC 999.
       01  N3-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE N3 = FUNCTION LENGTH ("ABCDE").
           MOVE N3 TO N3-E
           DISPLAY "L1=" N3-E.
           COMPUTE N3 = FUNCTION LENGTH (X7).
           MOVE N3 TO N3-E
           DISPLAY "L2=" N3-E.
           COMPUTE N3 = FUNCTION LENGTH (S6).
           MOVE N3 TO N3-E
           DISPLAY "L3=" N3-E.
           COMPUTE N3 = FUNCTION LENGTH (SS).
           MOVE N3 TO N3-E
           DISPLAY "L4=" N3-E.
           COMPUTE N3 = FUNCTION LENGTH (ED).
           MOVE N3 TO N3-E
           DISPLAY "L5=" N3-E.
           COMPUTE N3 = FUNCTION LENGTH (T (2)).
           MOVE N3 TO N3-E
           DISPLAY "L6=" N3-E.
           COMPUTE N3 = FUNCTION LENGTH (G).
           MOVE N3 TO N3-E
           DISPLAY "L7=" N3-E.
           COMPUTE N3 = FUNCTION LENGTH (T-TBL).
           MOVE N3 TO N3-E
           DISPLAY "L8=" N3-E.
           EXIT PROGRAM.
       END PROGRAM G85BF0504.

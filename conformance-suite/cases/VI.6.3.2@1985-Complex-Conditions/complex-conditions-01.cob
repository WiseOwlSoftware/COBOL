      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_6_3_2_3-T1_1
      *> rules: [1985-SR-VI.6.3.2.3-T1.1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.2.3 Table 1 row 1 (Complex Conditions). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0001 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-11.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-11 REFUSAL probe (PB5453), VI.6.3.2.3 Table 1:
      * simple-condition followed by NOT (Table 1 row 1).
      * Control: t1-control.cob (only the IF line differs).
      * Expected: refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1CTRL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC 9 VALUE 1.
       01  Y       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = 1 NOT Y = 2
               DISPLAY "OK"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_3_2_3-T1_2
      *> rules: [1985-SR-VI.6.3.2.3-T1.2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.2.3 Table 1 row 2 (Complex Conditions). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0001 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-11.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-11 REFUSAL probe (PB5453), VI.6.3.2.3 Table 1:
      * AND followed by OR (Table 1 row 2).
      * Control: t1-control.cob (only the IF line differs).
      * Expected: refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1CTRL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC 9 VALUE 1.
       01  Y       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = 1 AND OR Y = 2
               DISPLAY "OK"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_3_2_3-T1_3
      *> rules: [1985-SR-VI.6.3.2.3-T1.3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.2.3 Table 1 row 3 (Complex Conditions). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0001 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-11.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-11 REFUSAL probe (PB5453), VI.6.3.2.3 Table 1:
      * NOT followed by NOT (Table 1 row 3).
      * Control: t1-control.cob (only the IF line differs).
      * Expected: refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1CTRL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC 9 VALUE 1.
       01  Y       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NOT NOT X = 1
               DISPLAY "OK"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_3_2_3-T1_4
      *> rules: [1985-SR-VI.6.3.2.3-T1.4]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.2.3 Table 1 row 4 (Complex Conditions). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0001 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-11.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-11 REFUSAL probe (PB5453), VI.6.3.2.3 Table 1:
      * left paren followed by AND (Table 1 row 4).
      * Control: t1-control.cob (only the IF line differs).
      * Expected: refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1CTRL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC 9 VALUE 1.
       01  Y       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF ( AND X = 1 )
               DISPLAY "OK"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_3_2_3-T1_5
      *> rules: [1985-SR-VI.6.3.2.3-T1.5]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.2.3 Table 1 row 5 (Complex Conditions). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0001 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-11.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-11 REFUSAL probe (PB5453), VI.6.3.2.3 Table 1:
      * right paren followed by left paren (row 5).
      * Control: t1-control.cob (only the IF line differs).
      * Expected: refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1CTRL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC 9 VALUE 1.
       01  Y       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF (X = 1) (Y = 1)
               DISPLAY "OK"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: pb5924-paren-nested-conditions-85
      *> rules: [1985-SR-VI.6.3.2.3-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.2.3 (cite.py: OK): "There must be a one-to-one correspondence between left and right parentheses"
      *> Properly paired nested parentheses compile and bind as written; without
      *> them NOT, AND, OR precedence applies (T3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       01  C PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           IF ((A = 1) AND ((NOT B = 9) OR (C = 0)))
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF.
           IF (A = 0 OR (NOT B = 2)) AND C = 3
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF.
           IF A = 1 OR NOT B = 2 AND C = 0
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PARENOK.
      *>--- test
      *> id: pb5924-paren-right-before-left-85
      *> rules: [1985-SR-VI.6.3.2.3-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.2.3 (cite.py: OK): "There must be a one-to-one correspondence between left and right parentheses"
      *> A right parenthesis to the left of its left parenthesis in a condition
      *> ("A = 1 ) AND ( B = 2") is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF A = 1 ) AND ( B = 2
               DISPLAY "BOTH"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: pb5924-paren-unbalanced-left-85
      *> rules: [1985-SR-VI.6.3.2.3-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.2.3 (cite.py: OK): "There must be a one-to-one correspondence between left and right parentheses"
      *> A condition with one more left parenthesis than right is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF ((A = 1) AND (B = 2)
               DISPLAY "BOTH"
           END-IF.
           STOP RUN.

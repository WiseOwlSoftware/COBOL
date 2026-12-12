      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-X_1_3_8_1-2
      *> rules: [1985-SR-X.1.3.8.1-2]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8.1 SR2 (Scope of Names). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-FIRST IS GLOBAL PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "MID".
           CALL "P9".
           DISPLAY "OUTER DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MID.
       PROCEDURE DIVISION.
       MID-PARA.
           DISPLAY "MID CALLS C1".
           CALL "C1".
           CALL "M2".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1 IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       C1-PARA.
           DISPLAY "IN C1".
           IF G-FIRST = "Y"
               MOVE "N" TO G-FIRST
               CALL "C1SUB".
       C1-EXIT.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1SUB.
       PROCEDURE DIVISION.
       C1SUB-PARA.
           CALL "C1"
               ON EXCEPTION DISPLAY "C1 NOT IN C1SUB SCOPE"
               NOT ON EXCEPTION DISPLAY "C1 REACHED FROM C1SUB"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM C1SUB.
       END PROGRAM C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M2.
       PROCEDURE DIVISION.
       M2-PARA.
           DISPLAY "M2 CALLS C1".
           CALL "C1".
           CALL "M3".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M3.
       PROCEDURE DIVISION.
       M3-PARA.
           DISPLAY "M3 CALLS C1".
           CALL "C1".
           EXIT PROGRAM.
       END PROGRAM M3.
       END PROGRAM M2.
       END PROGRAM MID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9.
       PROCEDURE DIVISION.
       P9-PARA.
           CALL "C1"
               ON EXCEPTION DISPLAY "C1 NOT IN P9 SCOPE"
               NOT ON EXCEPTION DISPLAY "C1 REACHED FROM P9"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM P9.
       END PROGRAM OUTER.
      *>--- test
      *> id: 1985-SR-X_1_3_8_1-3
      *> rules: [1985-SR-X.1.3.8.1-3]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8.1 SR3 (Scope of Names). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP".
           DISPLAY "BACK IN MAINP".
           CALL "NESTP".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NESTP.
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP".
           DISPLAY "BACK IN NESTP".
           EXIT PROGRAM.
       END PROGRAM NESTP.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CALL-COUNT PIC 9 VALUE 0.
       01  CALL-COUNT-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO CALL-COUNT.
           MOVE CALL-COUNT TO CALL-COUNT-E
           DISPLAY "IN SUBP " CALL-COUNT-E.
           IF CALL-COUNT = 1
               CALL "SUBIN".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBIN.
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP"
               ON EXCEPTION DISPLAY "SUBP NOT IN SUBIN SCOPE"
               NOT ON EXCEPTION DISPLAY "SUBP REACHED FROM SUBIN"
           END-CALL.
           EXIT PROGRAM.
       END PROGRAM SUBIN.
       END PROGRAM SUBP.
      *>--- test
      *> id: 1985-SR-X_1_3_8_1-p1
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> portable: unverified
      *>---
      *> §1985:X.1.3.8.1 p1 (Scope of Names). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X1381O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(6).
       PROCEDURE DIVISION.
       P-1.
           CALL "X1381N".
           MOVE X1381N TO W-X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X1381N.
       PROCEDURE DIVISION.
       N-1.
           EXIT PROGRAM.
       END PROGRAM X1381N.
       END PROGRAM X1381O.
      *>--- test
      *> id: pb5924-same-name-nested-programs-85
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.1 (cite.py: OK): "at least one of those two programs must be directly or indirectly contained"
      *> Two nested programs named INNER, each in a different separately compiled program, are legal;
      *> CALL, CANCEL and END PROGRAM reference them and each CALL reaches its own container's INNER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER1.
       PROCEDURE DIVISION.
       P1.
           CALL "INNER".
           CANCEL "INNER".
           CALL "OUTER2".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "INNER OF OUTER1".
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER2.
       PROCEDURE DIVISION.
       P3.
           CALL "INNER".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       P4.
           DISPLAY "INNER OF OUTER2".
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER2.
      *>--- test
      *> id: pb5924-same-name-separate-programs-85
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.1 (cite.py: OK): "at least one of those two programs must be directly or indirectly contained"
      *> Two separately compiled programs named DUPP, neither contained in another program, are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       P1.
           CALL "DUPP".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPP.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "FIRST DUPP".
           EXIT PROGRAM.
       END PROGRAM DUPP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPP.
       PROCEDURE DIVISION.
       P3.
           DISPLAY "SECOND DUPP".
           EXIT PROGRAM.
       END PROGRAM DUPP.
      *>--- test
      *> id: 1985-SR-X_1_3_8_2-p1
      *> rules: [1985-SR-X.1.3.8.2-p1]
      *> portable: unverified
      *>---
      *> §1985:X.1.3.8.2 p1 (Scope of Names). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X VALUE "A".
          88 W-A-ON VALUE "A".
       PROCEDURE DIVISION.
       P-1.
           CALL "XIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       DATA DIVISION.
       PROCEDURE DIVISION.
       I-1.
           DISPLAY "W-A=" W-A.
           IF W-A-ON DISPLAY "ON".
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT.
      *>--- test
      *> id: 1985-SR-X_1_3_8_2-p3
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> portable: unverified
      *>---
      *> §1985:X.1.3.8.2 p3 (Scope of Names). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT F1.
           CLOSE F1.
           CALL "XIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "x16f1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 GLOBAL.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       I-1.
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT.

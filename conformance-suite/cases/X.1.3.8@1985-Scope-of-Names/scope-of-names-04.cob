      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-outer-own-name-not-contained-85
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.2 (cite.py: OK): "A program cannot reference any condition-name"
      *> Both programs declare SHARED-X (the contained one GLOBAL): each program's reference is to its own item,
      *> never to the one declared in the program it contains.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-X PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       P1.
           CALL "INNER".
           DISPLAY SHARED-X.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-X GLOBAL PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
       P2.
           DISPLAY SHARED-X.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
      *>--- test
      *> id: pb5924-outer-refs-contained-condition-name-85
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.2 (cite.py: OK): "A program cannot reference any condition-name"
      *> The containing program references a condition-name declared in the program it contains: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       P1.
           CALL "INNER".
           IF INNER-YES DISPLAY "YES".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  INNER-F GLOBAL PIC X VALUE "Y".
           88  INNER-YES VALUE "Y".
       PROCEDURE DIVISION.
       P2.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
      *>--- test
      *> id: pb5924-outer-refs-contained-data-name-85
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:X.1.3.8.2 (cite.py: OK): "A program cannot reference any condition-name"
      *> The containing program references a GLOBAL data-name declared in the program it contains: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       P1.
           CALL "INNER".
           DISPLAY INNER-X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  INNER-X GLOBAL PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P2.
           DISPLAY INNER-X.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
      *>--- test
      *> id: 1985-SR-X_1_3_8_2-p5
      *> rules: [1985-SR-X.1.3.8.2-p5]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8.2 p5 (Scope of Names). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-16.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "x16o.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 GLOBAL.
       01 R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "O" GLOBAL.
          88 XC VALUE "O".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT F1.
           CLOSE F1.
           CALL "XIN".
           DISPLAY "OUTER X=" X.
           IF XC DISPLAY "OUTER XC".
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "OUTER F1 EMPTY".
           CLOSE F1.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "x16i.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(6).
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "I".
          88 XC VALUE "I".
       PROCEDURE DIVISION.
       I-1.
           DISPLAY "INNER X=" X.
           IF XC DISPLAY "INNER XC".
           OPEN OUTPUT F1.
           MOVE "INNER6" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY "INNER R1=" R1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT.

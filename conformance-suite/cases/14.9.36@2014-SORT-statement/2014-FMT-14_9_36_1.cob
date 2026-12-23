      *>--- conformance-case
      *> id: 2014-FMT-14_9_36_1
      *> rules: [2014-FMT-14.9.36.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.1 (SORT statement). A refusal: the rule forbids
      *> line 49 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "f1.dat"
               ORGANIZATION SEQUENTIAL.
           SELECT IX ASSIGN TO "ix.dat"
               ORGANIZATION INDEXED ACCESS DYNAMIC
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "f2.dat".
           SELECT F3 ASSIGN TO "f3.dat".
           SELECT SF ASSIGN TO "sf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       FD IX.
       01 IR.
          05 IK PIC X(4).
          05 IV PIC X(4).
       FD F2.
       01 R2 PIC X(8).
       FD F3.
       01 R3 PIC X(8).
       SD SF.
       01 SR1.
          05 SK PIC X(8).
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "ABC".
       01 B PIC X(8).
       01 N PIC 9(4) VALUE 1.
       01 M PIC 9(4).
       01 G1.
          05 X PIC X.
       01 G2.
          05 X PIC X.
       01 TB.
          05 E OCCURS 5 ASCENDING KEY IS EK
               INDEXED BY IX1.
             10 EK PIC 9.
             10 EV PIC 9.
       01 PT USAGE POINTER.
       01 BS PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = 9
               SORT SF ON ASCENDING KEY SK USING F2
                   INPUT PROCEDURE P2 GIVING F3
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       P2.
           CONTINUE.
       P3.
           CONTINUE.

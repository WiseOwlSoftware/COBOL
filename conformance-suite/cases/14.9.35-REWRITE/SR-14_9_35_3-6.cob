      *>--- conformance-case
      *> id: SR-14_9_35_3-6
      *> rules: [SR-14.9.35.3-6, 2014-SR-14.9.33.2-5,
      *>    2002-SR-14.8.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.3 SR6 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The rule holds "If record-name-1 is specified". The last
      *> REWRITE has the FILE phrase instead: WA is alphabetic, which no
      *> MOVE stores in the numeric record R2, but it is a valid sending
      *> operand of a MOVE, which is all that §2023:14.9.35.3 SR10,
      *> §2014:14.9.33.2 SR9 a) and §2002:14.8.33.2 SR10 a) ask. A compiler that checks it against
      *> the record of the file refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWFROM.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "RWFROM2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC 9(5).
       01 R2-X PIC X(5).
       WORKING-STORAGE SECTION.
       01 W1 PIC X(4) VALUE "ABCD".
       01 WA PIC A(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "1111111111" TO R1
           WRITE R1
           MOVE "2222222222" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           READ F1
           REWRITE R1 FROM W1
           READ F1
           REWRITE R1 FROM "XY"
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "[" R1 "]"
           READ F1
           DISPLAY "[" R1 "]"
           CLOSE F1
           OPEN OUTPUT F2
           MOVE 12345 TO R2
           WRITE R2
           CLOSE F2
           OPEN I-O F2
           READ F2
           REWRITE FILE F2 FROM WA
           CLOSE F2
           OPEN INPUT F2
           READ F2
           DISPLAY "[" R2-X "]"
           CLOSE F2
           STOP RUN.

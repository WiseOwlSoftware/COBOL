      *>--- conformance-case
      *> id: 1985-FMT-VII_4_3_2
      *> rules: [1985-FMT-VII.4.3.2, 1985-GR-VII.4.3.4-16]
      *> accept: [85]
      *> requires: [A.3-32, A.3-33, A.3-34, A.3-35, open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.2 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EXTEND and I-O each name two files at the end: the records
      *> added to F1 and F3 by the one, and those rewritten under the
      *> other, are read back. A compiler that opens the first file
      *> alone fails there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OPENF1"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "OPENF2"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "OPENF3"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(5).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(5).
       FD  F3
           LABEL RECORDS ARE STANDARD.
       01  R3 PIC X(5).
       WORKING-STORAGE SECTION.
       01  SW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           MOVE "ONE-1" TO R1.
           WRITE R1.
           MOVE "TWO-1" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           OPEN EXTEND F1.
           MOVE "ONE-2" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN I-O F2.
           READ F2 AT END DISPLAY "EOF2".
           MOVE "TWO-X" TO R2.
           REWRITE R2.
           CLOSE F2.
           OPEN INPUT F1 F2 OUTPUT F3.
           READ F1 AT END DISPLAY "EOF1".
           DISPLAY R1.
           READ F1 AT END DISPLAY "EOF1".
           DISPLAY R1.
           READ F1 AT END DISPLAY "EOF1".
           READ F2 AT END DISPLAY "EOF2".
           DISPLAY R2.
           MOVE "THREE" TO R3.
           WRITE R3.
           CLOSE F1 F2 F3.
           OPEN INPUT F3.
           READ F3 AT END DISPLAY "EOF3".
           DISPLAY R3.
           CLOSE F3.
           OPEN EXTEND F1 F3.
           MOVE "ONE-3" TO R1.
           WRITE R1.
           MOVE "THR-2" TO R3.
           WRITE R3.
           CLOSE F1 F3.
           OPEN I-O F1 F3.
           READ F1 AT END DISPLAY "EOF1".
           MOVE "ONE-X" TO R1.
           REWRITE R1.
           READ F3 AT END DISPLAY "EOF3".
           READ F3 AT END DISPLAY "EOF3".
           DISPLAY R3.
           MOVE "THR-X" TO R3.
           REWRITE R3.
           CLOSE F1 F3.
           OPEN INPUT F1 F3.
           PERFORM SHOW-F1 3 TIMES.
           PERFORM SHOW-F3 2 TIMES.
           CLOSE F1 F3.
           IF SW = 1
               OPEN INPUT F1 REVERSED F2 WITH NO REWIND
                    OUTPUT F3 WITH NO REWIND.
           STOP RUN.
       SHOW-F1.
           READ F1 AT END DISPLAY "EOF1".
           DISPLAY R1.
       SHOW-F3.
           READ F3 AT END DISPLAY "EOF3".
           DISPLAY R3.

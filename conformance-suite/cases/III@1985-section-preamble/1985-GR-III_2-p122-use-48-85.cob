      *>--- conformance-case
      *> id: 1985-GR-III_2-p122-use-48-85
      *> rules: [1985-GR-III.2-p122, 1985-GR-III.2-p92]
      *> accept: [85]
      *> requires: [A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> The four open modes: I-O reads and rewrites, EXTEND appends
      *> after the last record; a WRITE to a file open in the I-O
      *> mode ends 48.
      *> Sibling of the withdrawn 1985-GR-III_2-p122 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODES48.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MODES48.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  GOT PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1P.
           DISPLAY "USE " ST1.
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN I-O F1.
           READ F1.
           MOVE ST1 TO S1.
           MOVE "CCCC" TO R1.
           REWRITE R1.
           MOVE ST1 TO S2.
           CLOSE F1.
           OPEN EXTEND F1.
           MOVE "BBBB" TO R1.
           WRITE R1.
           MOVE ST1 TO S3.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           MOVE R1 TO GOT (1:4).
           READ F1.
           MOVE R1 TO GOT (5:4).
           CLOSE F1.
           DISPLAY "MODES " S1 S2 S3 " " GOT.
           OPEN I-O F1.
           READ F1.
           MOVE "DDDD" TO R1.
           WRITE R1.
           DISPLAY "UNREACHED".
           STOP RUN.

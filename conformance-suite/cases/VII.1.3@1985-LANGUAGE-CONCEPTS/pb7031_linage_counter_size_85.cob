      *>--- conformance-case
      *> id: pb7031_linage_counter_size_85
      *> rules: [1985-GR-VII.1.3.7-p1, 1985-GR-VII.3.7.4-9]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.7 p1 (LANGUAGE CONCEPTS). "The implicit
      *> description is that of an unsigned integer whose size is equal
      *> to the size of integer-1 or the data item referenced by
      *> data-name-1 in the LINAGE clause. LINAGE-COUNTER may be
      *> referenced only in Procedure Division statements." File A has
      *> LINAGE IS 12 LINES: integer-1 is 2 digits wide, so the counter
      *> is a 2-digit unsigned integer. File B has LINAGE IS WS-BODY,
      *> where WS-BODY is PIC 999: the counter is a 3-digit unsigned
      *> integer. After OPEN OUTPUT the counter is 1
      *> (§1985:VII.3.7.4 GR9d), so moving it to an
      *> alphanumeric item holds the integer in its own size: 01 for A,
      *> 001 for B. After one AFTER ADVANCING 2 LINES write the counter
      *> is 3: 03 and 003. LINAGE-COUNTER is qualified by file-name
      *> because two exist (§1985:VII.3.7.4 GR9b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "pb7031l-a.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "pb7031l-b.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  A LINAGE IS 12 LINES.
       01  A-REC PIC X(4).
       FD  B LINAGE IS WS-BODY LINES.
       01  B-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-BODY PIC 999 VALUE 100.
       01  A-TEXT PIC X(2).
       01  B-TEXT PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT A B.
           MOVE LINAGE-COUNTER OF A TO A-TEXT.
           MOVE LINAGE-COUNTER OF B TO B-TEXT.
           DISPLAY "OPEN A " A-TEXT " B " B-TEXT.
           MOVE "AAAA" TO A-REC.
           WRITE A-REC AFTER ADVANCING 2 LINES.
           MOVE "BBBB" TO B-REC.
           WRITE B-REC AFTER ADVANCING 2 LINES.
           MOVE LINAGE-COUNTER OF A TO A-TEXT.
           MOVE LINAGE-COUNTER OF B TO B-TEXT.
           DISPLAY "WRITE A " A-TEXT " B " B-TEXT.
           CLOSE A B.
           STOP RUN.

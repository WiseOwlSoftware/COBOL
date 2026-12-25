      *>--- conformance-case
      *> id: e85-same-area-optional-words-omitted
      *> rules: [1985-FMT-VIII.2.6.2, 1985-FMT-IX.2.8.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.6.2 and §1985:IX.2.8.2, the general format of the
      *> I-O-CONTROL paragraph: AREA and FOR of the SAME clause are
      *> optional words. The paragraph below writes SAME and SAME RECORD
      *> without them, for relative files (R1 to R4) and for indexed
      *> files (X1 to X4). In a SAME RECORD clause the record moved to
      *> the record area of one file is the record of the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DSAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R1 ASSIGN TO "S7DSAMR1"
               ORGANIZATION IS RELATIVE.
           SELECT R2 ASSIGN TO "S7DSAMR2"
               ORGANIZATION IS RELATIVE.
           SELECT R3 ASSIGN TO "S7DSAMR3"
               ORGANIZATION IS RELATIVE.
           SELECT R4 ASSIGN TO "S7DSAMR4"
               ORGANIZATION IS RELATIVE.
           SELECT X1 ASSIGN TO "S7DSAMX1"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X1-K.
           SELECT X2 ASSIGN TO "S7DSAMX2"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X2-K.
           SELECT X3 ASSIGN TO "S7DSAMX3"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X3-K.
           SELECT X4 ASSIGN TO "S7DSAMX4"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X4-K.
       I-O-CONTROL.
           SAME R1 R2
           SAME X1 X2
           SAME RECORD R3 R4
           SAME RECORD X3 X4.
       DATA DIVISION.
       FILE SECTION.
       FD  R1.
       01  R1-R PIC X(4).
       FD  R2.
       01  R2-R PIC X(4).
       FD  R3.
       01  R3-R PIC X(4).
       FD  R4.
       01  R4-R PIC X(4).
       FD  X1.
       01  X1-R.
           05 X1-K PIC X(2).
           05 X1-V PIC X(2).
       FD  X2.
       01  X2-R.
           05 X2-K PIC X(2).
           05 X2-V PIC X(2).
       FD  X3.
       01  X3-R.
           05 X3-K PIC X(2).
           05 X3-V PIC X(2).
       FD  X4.
       01  X4-R.
           05 X4-K PIC X(2).
           05 X4-V PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT R1 X1.
           MOVE "REL1" TO R1-R.
           WRITE R1-R INVALID KEY DISPLAY "R1 INVALID".
           MOVE "IDX1" TO X1-R.
           WRITE X1-R INVALID KEY DISPLAY "X1 INVALID".
           CLOSE R1 X1.
           OPEN OUTPUT R3 R4 X3 X4.
           MOVE "REL3" TO R3-R.
           DISPLAY "RECORD OF R4 " R4-R.
           MOVE "IDX3" TO X3-R.
           DISPLAY "RECORD OF X4 " X4-R.
           CLOSE R3 R4 X3 X4.
           STOP RUN.

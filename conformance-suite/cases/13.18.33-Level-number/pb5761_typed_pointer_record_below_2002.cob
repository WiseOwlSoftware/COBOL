      *>--- conformance-case
      *> id: pb5761_typed_pointer_record_below_2002
      *> rules: [GR-13.18.33.4-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5761, the edition below the TYPE clause. The FD
      *> record RP is described through a TYPEDEF and a TYPE clause,
      *> and USAGE POINTER, TYPEDEF and TYPE are all COBOL-2002
      *> additions: X3.23-1985 has none of them, so the program is
      *> refused at 85 (the accepted shape at 2002 is
      *> pb5761_typed_pointer_records).
      *> Fails if the 1985 compiler accepts the TYPEDEF or TYPE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5761TB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5761tb.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       01 RP TYPE PTR-T.
       WORKING-STORAGE SECTION.
       01 PTR-T TYPEDEF USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGH" TO R1
           WRITE R1
           CLOSE F1
           STOP RUN.

      *>--- conformance-case
      *> id: pb5761_typed_pointer_records
      *> rules: [GR-13.18.33.4-3, GR-12.4.6.4.4-2, GR-13.18.57.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5761. §2023:13.18.33.4 GR3: "Multiple level 1
      *> entries subordinate to a FD or SD entry represent implicit
      *> redefinitions of the same area"; §2023:12.4.6.4.4 GR2: the
      *> files of a record-area SAME clause "share a memory area for
      *> processing the current logical record". §2023:13.18.57.4 GR1:
      *> "The effect of the TYPE clause is as though the data
      *> description identified by type-name-1 had been coded in
      *> place", so RP, SRP and R2P are level-1 data-pointer records
      *> exactly as if written USAGE POINTER TO TPT, and PTR-T is not
      *> STRONG, so nothing bars them from a shared area. RP shares
      *> F1's area with R1, SRP shares S1's with SR1, and R2P (F2's
      *> only record) shares F1's through the SAME RECORD AREA clause.
      *> Expected: a record written from R1 and read back is R1's
      *> content (§2023:14.9.30.4 GR13c: "the record is made available
      *> in the record area"); each pointer record then holds what a
      *> SET or ALLOCATE stores in it while F1 is open.
      *> Fails if the compiler refuses a TYPE-declared pointer record
      *> of a shared area (COBOL0899 before kb/Work PB5761, while the
      *> same record written USAGE POINTER compiled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5761TP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5761tp1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb5761tp2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S1 ASSIGN TO "pb5761tps.srt".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       01 RP TYPE PTR-T.
       FD F2.
       01 R2P TYPE PTR-T.
       SD S1.
       01 SR1 PIC X(8).
       01 SRP TYPE PTR-T.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TPT.
       01 V TYPE TPT BASED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGH" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1=" R1
           SET RP TO NULL
           IF RP = NULL DISPLAY "RP NULL" ELSE DISPLAY "RP SET" END-IF
           ALLOCATE V RETURNING R2P
           IF R2P = NULL DISPLAY "R2P NULL" ELSE DISPLAY "R2P SET"
           END-IF
           CLOSE F1
           STOP RUN.

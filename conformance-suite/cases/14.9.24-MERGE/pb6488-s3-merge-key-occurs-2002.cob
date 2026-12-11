*>--- conformance-case
*> id: pb6488-s3-merge-key-occurs-2002
*> rules: [SR-14.9.24.3-4]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S3: the 2002 counterpart of pb1173-merge-key-occurs, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB1173 — A MERGE KEY UNDER OCCURS IS REFUSED BY §2023:14.9.24.3 SR4b AND f).
      *>   cite.py --check 14.9.24.3 "Key data names shall not be subject to any OCCURS clauses." ->
      *>     OK §2023:14.9.24.3 SR4b
      *> The MERGE twin of negative/pb1173-sort-file-key-occurs, through the same key-admissibility predicate.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S3X09.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173mc.tmp".
           SELECT MI1 ASSIGN TO "pb1173mc1.dat".
           SELECT MI2 ASSIGN TO "pb1173mc2.dat".
           SELECT MO1 ASSIGN TO "pb1173mco.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KOCC PIC X OCCURS 2.
       FD MI1.
       01 M1R PIC X(3).
       FD MI2.
       01 M2R PIC X(3).
       FD MO1.
       01 MOR PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY KOCC USING MI1 MI2 GIVING MO1
           STOP RUN.

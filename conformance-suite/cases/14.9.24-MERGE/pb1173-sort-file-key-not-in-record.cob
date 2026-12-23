*>--- conformance-case
*> id: pb1173-sort-file-key-not-in-record
*> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6,
*>    2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY MUST BE DESCRIBED IN A RECORD OF THE SORT FILE.
      *>   cite.py --check 14.9.40.3 "The data items identified by key data-names shall be described in records
      *>     associated with file-name-1." -> OK §2023:14.9.40.3 SR6a
      *> WK is a WORKING-STORAGE item, not part of any record of SW, so it cannot be a key.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173NR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173nr.tmp".
           SELECT IN1 ASSIGN TO "pb1173nri.dat".
           SELECT OU1 ASSIGN TO "pb1173nro.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
       FD IN1.
       01 IR PIC X(1).
       FD OU1.
       01 OR1 PIC X(1).
       WORKING-STORAGE SECTION.
       01 WK PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY WK USING IN1 GIVING OU1
           STOP RUN.

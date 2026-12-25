      *>--- conformance-case
      *> id: e85-sort-giving-invalid-key-use
      *> rules: [1985-GR-XI.4.4.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR12: the records are written to the GIVING
      *> file "as if a WRITE statement without any optional phrases had
      *> been executed", and "any associated USE AFTER EXCEPTION/ERROR
      *> procedures are executed". The second record repeats the prime
      *> record key AA of the indexed GIVING file: the invalid key
      *> condition exists, the first character of the I-O status is 2
      *> (§1985:IX.1.3.4) and the USE procedure runs. It returns, and
      *> the next record is written: the file holds the first AA and
      *> BB. A compiler that ends the run, or stops the output at the
      *> condition, does not show BB03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C33.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85C33.DAT".
           SELECT X ASSIGN TO "E85C33X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-K
               FILE STATUS IS ST.
           SELECT SF ASSIGN TO "E85C33W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(4).
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-V PIC X(2).
       SD  SF.
       01  S-R.
           05 S-K PIC X(2).
           05 S-V PIC X(2).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "NO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X.
       D1-P.
           DISPLAY "USE X " ST (1:1).
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           MOVE "BB03" TO F-R.
           WRITE F-R.
           MOVE "AA01" TO F-R.
           WRITE F-R.
           MOVE "AA02" TO F-R.
           WRITE F-R.
           CLOSE F.
           SORT SF ON ASCENDING KEY S-K
               WITH DUPLICATES IN ORDER
               USING F
               GIVING X.
           DISPLAY "AFTER SORT".
           OPEN INPUT X.
           PERFORM R1 2 TIMES.
           READ X
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " X-R.
           CLOSE X.
           STOP RUN.
       R1.
           READ X AT END DISPLAY "EARLY END".
           DISPLAY X-R.

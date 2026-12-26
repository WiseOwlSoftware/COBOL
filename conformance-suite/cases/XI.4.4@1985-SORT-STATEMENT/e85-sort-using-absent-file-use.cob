      *>--- conformance-case
      *> id: e85-sort-using-absent-file-use
      *> rules: [1985-GR-XI.4.4.4-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR9: the USING file is initiated "as if an OPEN
      *> statement with the INPUT phrase had been executed", and "These
      *> implicit functions are performed such that any associated USE
      *> AFTER EXCEPTION/ERROR procedures are executed". The file is
      *> not present and not optional: the implied OPEN gives the I-O
      *> status 35 (§1985:VII.1.3.5) and the USE procedure of the file
      *> shows it. The procedure ends the run, so what the implementor
      *> does after a critical status decides nothing. A compiler that
      *> takes the file as empty, or runs no USE procedure for the
      *> implied OPEN, shows another line.
      *> The SORT before it reads the file P, which is present, to its
      *> end. Each record is obtained "as if a READ statement with the
      *> NEXT and the AT END phrases had been executed" (GR9b), so the
      *> end of the file does not execute the USE procedure of P. A
      *> compiler that executes it shows USE P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C31.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85C31.DAT"
               FILE STATUS IS ST.
           SELECT P ASSIGN TO "E85C31P.DAT".
           SELECT G ASSIGN TO "E85C31G.DAT".
           SELECT SF ASSIGN TO "E85C31W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(4).
       FD  P.
       01  P-R PIC X(4).
       FD  G.
       01  G-R PIC X(4).
       SD  SF.
       01  S-R.
           05 S-K PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "NO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "USE F " ST.
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON P.
       D2-P.
           DISPLAY "USE P".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT P.
           MOVE "BBBB" TO P-R.
           WRITE P-R.
           MOVE "AAAA" TO P-R.
           WRITE P-R.
           CLOSE P.
           SORT SF ON ASCENDING KEY S-K
               USING P
               GIVING G.
           OPEN INPUT G.
           READ G AT END DISPLAY "EARLY END".
           DISPLAY G-R.
           READ G AT END DISPLAY "EARLY END".
           DISPLAY G-R.
           CLOSE G.
           DISPLAY "BEFORE SORT".
           SORT SF ON ASCENDING KEY S-K
               USING F
               GIVING G.
           DISPLAY "AFTER SORT " ST.
           STOP RUN.

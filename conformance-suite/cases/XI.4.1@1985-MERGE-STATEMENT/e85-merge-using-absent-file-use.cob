      *>--- conformance-case
      *> id: e85-merge-using-absent-file-use
      *> rules: [1985-GR-XI.4.1.4-7, 1985-SR-XI.4.1.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR7: each USING file is initiated "as if an
      *> OPEN statement with the INPUT phrase had been executed", and
      *> "These implicit functions are performed such that any
      *> associated USE AFTER EXCEPTION/ERROR procedures are executed."
      *> F2 is not present and not optional: the implied OPEN gives the
      *> I-O status 35 (§1985:VII.1.3.5) and the USE procedure of the
      *> file shows it. The procedure ends the run, so what the
      *> implementor does after a critical status decides nothing. A
      *> compiler that takes the file as empty, or runs no USE
      *> procedure for the implied OPEN, shows another line.
      *> "If an output procedure is specified, this initiation is
      *> performed before control passes to the output procedure": the
      *> line of OUT-P does not appear. A compiler that opens the files
      *> at the first RETURN shows it.
      *> Each record is obtained "as if a READ statement with the NEXT
      *> and the AT END phrases had been executed": the first MERGE
      *> reads F1 and F3 to their ends, and the USE procedure of F1,
      *> which would show the status 10, is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C32.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85C32A.DAT"
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "E85C32B.DAT"
               FILE STATUS IS ST.
           SELECT F3 ASSIGN TO "E85C32C.DAT".
           SELECT G ASSIGN TO "E85C32G.DAT".
           SELECT SF ASSIGN TO "E85C32W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  G.
       01  G-R PIC X(4).
       SD  SF.
       01  S-R.
           05 S-K PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "NO".
       01  S1 PIC XX VALUE "NO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D1-P.
           DISPLAY "USE F2 " ST.
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D2-P.
           DISPLAY "USE F1 " S1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "ONE1" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F3.
           MOVE "TWO2" TO R3.
           WRITE R3.
           CLOSE F3.
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F3
               GIVING G.
           DISPLAY "FIRST MERGE DONE".
           DISPLAY "BEFORE MERGE".
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-S.
           DISPLAY "AFTER MERGE " ST.
           STOP RUN.
       OUT-S SECTION.
       OUT-P.
           DISPLAY "IN OUTPUT PROCEDURE".
           RETURN SF AT END DISPLAY "NO RECORD".

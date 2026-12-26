      *>--- conformance-case
      *> id: e85-merge-giving-open-fails-use
      *> rules: [1985-GR-XI.4.1.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR11 a: the processing of the GIVING file is
      *> initiated "as if an OPEN statement with the OUTPUT phrase had
      *> been executed", and "These implicit functions are performed
      *> such that any associated USE AFTER EXCEPTION/ERROR procedures
      *> are executed".
      *> G was closed with lock, so the implied OPEN gives the I-O
      *> status 38 (§1985:VII.1.3.5: "an OPEN statement is attempted on
      *> a file previously closed with lock") and the USE procedure of
      *> G shows it. It ends the run unit, so what the implementor does
      *> after a critical status decides nothing.
      *> Fails if the USE procedure is executed for the implied WRITE
      *> alone and a failed implied OPEN is passed over (AFTER MERGE)
      *> or ends the run unit without it (no line after BEFORE MERGE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85MGOPN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85MGOA.DAT".
           SELECT F2 ASSIGN TO "E85MGOB.DAT".
           SELECT G ASSIGN TO "E85MGOG.DAT"
               FILE STATUS IS ST.
           SELECT SF ASSIGN TO "E85MGOW.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC 9.
       FD  F2.
       01  R2 PIC 9.
       FD  G.
       01  G-R PIC 9.
       SD  SF.
       01  S-R.
           05  S-K PIC 9.
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "NO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G.
       D1-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2 G.
           MOVE 1 TO R1.
           WRITE R1.
           MOVE 2 TO R2.
           WRITE R2.
           CLOSE F1 F2.
           CLOSE G WITH LOCK.
           DISPLAY "BEFORE MERGE " ST.
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               GIVING G.
           DISPLAY "AFTER MERGE " ST.
           STOP RUN.

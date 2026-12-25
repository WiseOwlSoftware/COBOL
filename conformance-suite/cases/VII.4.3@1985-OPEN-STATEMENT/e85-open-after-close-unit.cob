      *>--- conformance-case
      *> id: e85-open-after-close-unit
      *> rules: [1985-GR-VII.4.3.4-5]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR5: "Following the initial execution of an OPEN
      *> statement for a file, each subsequent OPEN statement execution
      *> for that same file must be preceded by the execution of a CLOSE
      *> statement, without the REEL, UNIT, or LOCK phrase, for that
      *> file."
      *> CLOSE F UNIT leaves the file open: the OPEN after it is
      *> unsuccessful and the I-O status is 41, "An OPEN statement is
      *> attempted for a file in the open mode" (§1985:VII.1.3.5). After
      *> CLOSE F without the phrase the OPEN is successful, 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DOCU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DOCU.DAT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "OPEN AFTER CLOSE UNIT " ST.
           CLOSE F.
           OPEN INPUT F.
           DISPLAY "OPEN AFTER CLOSE " ST.
           CLOSE F.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT F.
           MOVE "REC1" TO F-R.
           WRITE F-R.
           CLOSE F.
           OPEN INPUT F.
           CLOSE F UNIT.
           OPEN INPUT F.
           DISPLAY "OPEN SUCCESSFUL AFTER CLOSE UNIT".
           STOP RUN.

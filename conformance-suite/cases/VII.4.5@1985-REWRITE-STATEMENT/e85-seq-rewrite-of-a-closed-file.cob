      *>--- conformance-case
      *> id: e85-seq-rewrite-of-a-closed-file
      *> rules: [1985-GR-VII.4.5.4-1]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.5.4 GR1: the file "must be open in the I-O mode at
      *> the time of execution of this statement." F was open in the
      *> I-O mode, its record was read, and it is closed again when the
      *> REWRITE statement is executed: the statement is unsuccessful.
      *> A compiler that looks at the mode of the last OPEN statement
      *> rewrites the record or fails otherwise. Two I-O statuses
      *> apply, 49 (the file is not open in the I-O mode) and 43 (the
      *> last statement for the file was not a READ), and "If more than
      *> one value applies, the implementor determines which of the
      *> applicable values to place in the I-O status"
      *> (§1985:VII.1.3.5): either is accepted and any other is shown.
      *> The USE procedure ends the run, so what the implementor does
      *> after a critical status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610W1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M610W1.DAT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-P.
           IF ST = "43" OR "49"
               DISPLAY "CLOSED FILE REFUSED"
           ELSE
               DISPLAY "CLOSED FILE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "OLD1" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY "READ " F-REC " " ST.
           CLOSE F.
           DISPLAY "CLOSED " ST.
           REWRITE F-REC.
           DISPLAY "REWRITTEN".
           STOP RUN.

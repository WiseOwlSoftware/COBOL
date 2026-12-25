      *>--- conformance-case
      *> id: rewrite-of-a-closed-sequential-file-85
      *> rules: [1985-GR-VII.4.3.4-4]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR4: "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements." S was open in the I-O mode and is
      *> closed when the REWRITE is executed, so the REWRITE is
      *> unsuccessful. Its status is 49, the file is not open in the I-O
      *> mode, or 43, the last statement for the file was not a READ:
      *> "If more than one value applies, the implementor determines
      *> which of the applicable values to place in the I-O status"
      *> (§1985:VII.1.3.5). Another status is shown. The USE procedure
      *> reads the record back, which is the old one, and ends the run.
      *> A compiler that keeps the mode of the last OPEN after CLOSE
      *> carries the REWRITE out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609RWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "m609rwc.dat"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       D1-P.
           IF ST = "43" OR "49"
               DISPLAY "REWRITE REFUSED"
           ELSE
               DISPLAY "STATUS " ST.
           OPEN INPUT S.
           READ S AT END DISPLAY "NO RECORD".
           DISPLAY R.
           CLOSE S.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT S.
           MOVE "OLD1" TO R.
           WRITE R.
           CLOSE S.
           OPEN I-O S.
           READ S AT END DISPLAY "NO RECORD".
           DISPLAY "READ " ST.
           CLOSE S.
           DISPLAY "CLOSE " ST.
           REWRITE R.
           DISPLAY "REWRITTEN " ST.
           STOP RUN.

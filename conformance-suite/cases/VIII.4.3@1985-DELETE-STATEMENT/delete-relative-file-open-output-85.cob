      *>--- conformance-case
      *> id: delete-relative-file-open-output-85
      *> rules: [1985-GR-VIII.4.3.4-1]
      *> accept: [85]
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.3.4 GR1: the file "must be open in the I-O mode
      *> at the time of the execution of this statement." The file is
      *> open in the output mode, and the DELETE statement names the
      *> record just written. The statement is unsuccessful:
      *> §1985:VIII.1.3.4 gives the I-O status 49 to a DELETE
      *> "attempted on a file not open in the I-O mode". The USE
      *> procedure shows the status and ends the run unit. Fails if
      *> DELETE is refused in the input mode alone: the last DISPLAY is
      *> reached, or the status is another one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELRLOU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELRLOU.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R.
           05 F-K PIC X(2).
           05 F-V PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "DELETE FROM OUTPUT " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           MOVE "K1V1" TO F-R.
           MOVE 1 TO RK.
           WRITE F-R.
           DISPLAY "WRITTEN " FS.
           DELETE F RECORD.
           DISPLAY "SUCCESSFUL: DELETE FROM OUTPUT".
           STOP RUN.

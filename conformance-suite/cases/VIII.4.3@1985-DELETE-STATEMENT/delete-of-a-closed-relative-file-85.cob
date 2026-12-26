      *>--- conformance-case
      *> id: delete-of-a-closed-relative-file-85
      *> rules: [1985-GR-VIII.4.3.4-1]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.3.4 GR1: the file "must be open in the I-O mode
      *> at the time of the execution of this statement." The file was
      *> open in the I-O mode and is closed again when the DELETE
      *> statement names its record. The statement is unsuccessful:
      *> §1985:VIII.1.3.4 gives the I-O status 49 to a DELETE
      *> "attempted on a file not open in the I-O mode". The USE
      *> procedure shows the status and ends the run unit. Fails if
      *> the mode of the last OPEN statement still counts after the
      *> CLOSE: the last DISPLAY is reached, or the status is another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELRLCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELRLCL.DAT"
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
           DISPLAY "DELETE OF A CLOSED FILE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           MOVE "K1V1" TO F-R.
           MOVE 1 TO RK.
           WRITE F-R.
           DISPLAY "WRITTEN " FS.
           CLOSE F.
           OPEN I-O F.
           DISPLAY "I-O " FS.
           CLOSE F.
           DISPLAY "CLOSED " FS.
           DELETE F RECORD.
           DISPLAY "SUCCESSFUL: DELETE OF A CLOSED FILE".
           STOP RUN.

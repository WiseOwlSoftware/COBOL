      *>--- conformance-case
      *> id: rewrite-with-use-of-another-file-relative-85
      *> rules: [1985-SR-VIII.4.6.3-4]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-with-use-of-another-file-relative-85-control
      *>---
      *> §1985:VIII.4.6.3 SR4:
      *> "The INVALID KEY phrase must be specified in the REWRITE
      *> statement for relative files in the random or dynamic access
      *> mode for which an appropriate USE AFTER STANDARD EXCEPTION
      *> procedure is not specified."
      *> The one USE procedure of the program is for G, another file. A
      *> compiler that any USE procedure satisfies accepts the marked
      *> REWRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUOFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwuofr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT G ASSIGN TO "RWUOFRG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  G-REC PIC X(4).
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           MOVE 1 TO RK.
           MOVE "ABCD" TO R.
<<         REWRITE R.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.

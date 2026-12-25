      *>--- conformance-case
      *> id: rewrite-invalid-key-missing-relative-dynamic
      *> rules: [1985-SR-VIII.4.6.3-4]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-invalid-key-missing-relative-dynamic-control
      *>---
      *> The leg of §1985:VIII.4.6.3 SR4: dynamic access mode, no
      *> INVALID KEY phrase and no applicable USE procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNOID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwnoid.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           MOVE 1 TO K.
           MOVE "ABCD" TO R.
<<         REWRITE R.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.

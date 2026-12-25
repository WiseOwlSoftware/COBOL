      *>--- conformance-case
      *> id: rewrite-relative-only-not-invalid-key-85
      *> rules: [1985-SR-VIII.4.6.3-4]
      *> flag: {kind: syntax, at: [85], why: "the REWRITE statement is
      *>    in the program, and declaratives are not"}
      *> control: rewrite-invalid-key-missing-relative-dynamic-control
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.6.3 SR4: "The INVALID KEY phrase must be
      *> specified in the REWRITE statement for relative files in the
      *> random or dynamic access mode for which an appropriate USE
      *> AFTER STANDARD EXCEPTION procedure is not specified."
      *> The program has no declaratives, and the REWRITE statement has
      *> the NOT INVALID KEY phrase alone. Fails if either phrase passes
      *> for the INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNIK.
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
<<         REWRITE R NOT INVALID KEY DISPLAY "REWRITTEN".
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.

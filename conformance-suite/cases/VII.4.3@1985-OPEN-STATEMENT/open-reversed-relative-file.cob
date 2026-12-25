      *>--- conformance-case
      *> id: open-reversed-relative-file
      *> rules: [1985-SR-VII.4.3.3-1]
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: open-reversed-relative-file-control
      *>---
      *> §1985:VII.4.3.3 SR1: "The REVERSED phrase can only be used with
      *> sequential files." REVERSED is an obsolete element too, so the
      *> control marks the same phrase, over a sequential file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPREV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "oprev.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN INPUT F REVERSED.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.

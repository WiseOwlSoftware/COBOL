      *>--- conformance-case
      *> id: same-area-third-file-external-85
      *> rules: [1985-SR-VII.2.13.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: same-area-third-file-external-85-control
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR2: "File-name-1 and file-name-2 may not
      *> reference an external file connector." File-name-2 is
      *> repeated in this clause, and only its second one, F3, is
      *> external.
      *> Fails if only the first two names of the clause are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samex31.dat".
           SELECT F2 ASSIGN TO "samex32.dat".
           SELECT F3 ASSIGN TO "samex33.dat".
       I-O-CONTROL.
<<         SAME AREA FOR F1 F2 F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3 IS EXTERNAL.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.

      *>--- conformance-case
      *> id: same-area-external-file-85
      *> rules: [1985-SR-VII.2.13.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: same-area-external-file-85-control
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR2: "File-name-1 and file-name-2 may not
      *> reference an external file connector." The clause has no
      *> RECORD phrase, and file-name-1 is the external file F1.
      *> Fails if only the clause with the RECORD phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samext1.dat".
           SELECT F2 ASSIGN TO "samext2.dat".
           SELECT F3 ASSIGN TO "samext3.dat".
       I-O-CONTROL.
<<         SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.

      *>--- conformance-case
      *> id: r85-same-record-area-external-file-name-1
      *> rules: [1985-SR-VII.2.13.3-2, 1985-SR-XI.2.5.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-same-record-area-external-file-name-1-control
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR2: "File-name-1 and file-name-2 may not
      *> reference an external file connector." File-name-1 is the
      *> external file F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85D3F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85D3F1.DAT".
           SELECT F2 ASSIGN TO "R85D3F2.DAT".
           SELECT F3 ASSIGN TO "R85D3F3.DAT".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR F1 F2.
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

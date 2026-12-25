      *>--- conformance-case
      *> id: r85-same-record-area-omits-a-file
      *> rules: [1985-SR-VII.2.13.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-same-record-area-omits-a-file-control
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR3: "If one or more file-names of a SAME
      *> AREA clause appear in a SAME RECORD AREA clause, all of the
      *> file-names in that SAME AREA clause must appear in the SAME
      *> RECORD AREA clause." F1 of the SAME AREA clause appears in the
      *> SAME RECORD AREA clause, and F2 does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ADF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85ADF1.DAT".
           SELECT F2 ASSIGN TO "R85ADF2.DAT".
           SELECT F3 ASSIGN TO "R85ADF3.DAT".
       I-O-CONTROL.
<<         SAME AREA FOR F1 F2 SAME RECORD AREA FOR F1 F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.

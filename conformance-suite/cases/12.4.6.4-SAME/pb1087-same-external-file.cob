      *>--- conformance-case
      *> id: pb1087-same-external-file
      *> rules: [2002-SR-12.3.6.2-3, 2014-SR-12.4.6.2-3, SR-12.4.6.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1087-same-external-file-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR3 (§2014:12.4.6.2 SR3, §2002:12.3.6.2
      *> SR3), a rule for every format of the SAME clause:
      *> "File-name-1 and file-name-2 shall not reference an external
      *> file connector." In SAME AREA F1 is
      *> external.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1087N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1087n2-1.dat".
           SELECT F2 ASSIGN TO "pb1087n2-2.dat".
       I-O-CONTROL.
<<         SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS EXTERNAL.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.

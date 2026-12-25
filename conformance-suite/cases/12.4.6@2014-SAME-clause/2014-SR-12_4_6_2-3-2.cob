      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-3-2
      *> rules: [2002-SR-12.3.6.2-3, 2014-SR-12.4.6.2-3, SR-12.4.6.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_6_2-3-2-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR3 (§2014:12.4.6.2 SR3, §2002:12.3.6.2
      *> SR3), a rule for every format of the SAME clause:
      *> "File-name-1 and file-name-2 shall not reference an external
      *> file connector." In SAME SORT AREA
      *> F2 is external.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESR3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samesr3c-1.dat".
           SELECT F2 ASSIGN TO "samesr3c-2.dat".
           SELECT S1 ASSIGN TO "smxs.dat".
       I-O-CONTROL.
<<         SAME SORT AREA FOR S1 F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2 IS EXTERNAL.
       01 F2-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.

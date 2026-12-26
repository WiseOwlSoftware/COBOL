      *>--- conformance-case
      *> id: same-record-area-file-not-in-file-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2,
      *>    2002-SR-12.3.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same-record-area-file-not-in-file-control-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR2 (§2014:12.4.6.2 SR2, §2002:12.3.6.2 SR2):
      *> "File-name-1 and file-name-2 shall be specified in the
      *> FILE-CONTROL paragraph of the source element that contains this
      *> SAME clause."
      *> NOPE, in a record-area format SAME clause, is not. Fails if
      *> only the names of the file-area format are looked up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMRNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samrnf1.dat".
           SELECT F2 ASSIGN TO "samrnf2.dat".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR F1 NOPE.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "SHARED" TO F1-REC
           DISPLAY F2-REC
           CLOSE F1
           STOP RUN.

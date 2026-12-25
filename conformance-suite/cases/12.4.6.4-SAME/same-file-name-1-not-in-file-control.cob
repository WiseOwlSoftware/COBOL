      *>--- conformance-case
      *> id: same-file-name-1-not-in-file-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2, 2002-SR-12.3.6.2-2,
      *>    1985-SR-VII.2.13.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: same-file-name-1-not-in-file-control-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR2: "File-name-1 and file-name-2 shall be
      *> specified in the FILE-CONTROL paragraph of the source element
      *> that contains this SAME clause." §1985:VII.2.13.3 SR1 the same.
      *> NOPE, the first file-name of the clause, is not. Fails if only
      *> the names after the first are looked up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFN1NF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "sfn1nf1.dat".
           SELECT F2 ASSIGN TO "sfn1nf2.dat".
       I-O-CONTROL.
<<         SAME AREA FOR NOPE F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SFN1NF.

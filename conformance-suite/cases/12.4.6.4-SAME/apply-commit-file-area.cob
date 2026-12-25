      *>--- conformance-case
      *> id: apply-commit-file-area
      *> rules: [SR-12.4.6.4.3-11]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-file-area-control
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR11: "A file or record area that is subject
      *> to an APPLY COMMIT clause shall not be specified with another
      *> file or record area that is not subject to an APPLY COMMIT
      *> clause." The clause is of the file-area format, and the file
      *> subject to APPLY COMMIT is the second one, G. Fails if only
      *> the record-area format is looked at, or only the first
      *> file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16ACF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A16ACF1.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT G ASSIGN TO "A16ACF2.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT H ASSIGN TO "A16ACF3.DAT"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
<<         SAME AREA FOR F G.
           APPLY COMMIT ON G.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       FD  G.
       01  G-REC PIC X(10).
       FD  H.
       01  H-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.

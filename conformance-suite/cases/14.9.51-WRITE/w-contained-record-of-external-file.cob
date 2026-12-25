      *>--- conformance-case
      *> id: w-contained-record-of-external-file
      *> rules: [SR-14.9.51.3-21, 2014-SR-14.9.47.2-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: write-contained-external-record-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3 SR21: "If record-name-1 is defined in a
      *> containing program and is referenced in a contained program,
      *> the file description entry for the file-name associated with
      *> record-name-1 shall contain a GLOBAL clause." F1 is external
      *> in both programs, so the GLOBAL clause rule of 13.18.27.3
      *> leaves the record to SR21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4wext.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS EXTERNAL.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT F1.
           CALL "C4WXTI".
           CLOSE F1.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WXTI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4wext.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS EXTERNAL.
       01 R2 PIC X(5).
       PROCEDURE DIVISION.
       M.
           MOVE "INNER" TO R1.
<<         WRITE R1.
           EXIT PROGRAM.
       END PROGRAM C4WXTI.
       END PROGRAM C4WXT.

      *>--- conformance-case
      *> id: write-invalid-key-sequential-org
      *> rules: [SR-14.9.51.3-2, 2014-SR-14.9.47.2-2,
      *>     2002-SR-14.8.47.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: write-format-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "If the organization of the write file is
      *> sequential, format 1 shall be specified." The marked line
      *> breaks it: INVALID KEY belongs to format 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB691N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "PB691N1S.dat".
           SELECT R ASSIGN TO "PB691N1R.dat"
               ORGANIZATION IS RELATIVE.
           SELECT X ASSIGN TO "PB691N1X.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       FD R.
       01 R-REC PIC X(4).
       FD X.
       01 X-REC.
          05 X-KEY PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT S R X.
           MOVE "AAAA" TO S-REC R-REC X-KEY.
<<         WRITE S-REC INVALID KEY CONTINUE
           END-WRITE.
           WRITE R-REC.
           WRITE X-REC.
           CLOSE S R X.
           DISPLAY "OK".
           STOP RUN.

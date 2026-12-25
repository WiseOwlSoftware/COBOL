      *>--- conformance-case
      *> id: w-advancing-on-indexed
      *> rules: [SR-14.9.51.3-3, 2014-SR-14.9.47.2-3,
      *>     2002-SR-14.8.47.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: write-format-refusal-control
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "If the organization of the write file is
      *> indexed or relative, format 2 shall be specified." The marked
      *> line breaks it: ADVANCING belongs to format 1 and X is
      *> indexed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WAIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "C4WAIXS.dat".
           SELECT R ASSIGN TO "C4WAIXR.dat"
               ORGANIZATION IS RELATIVE.
           SELECT X ASSIGN TO "C4WAIXX.dat"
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
           WRITE S-REC
           END-WRITE.
           WRITE R-REC.
<<         WRITE X-REC BEFORE ADVANCING 1 LINE.
           CLOSE S R X.
           DISPLAY "OK".
           STOP RUN.

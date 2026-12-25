      *>--- conformance-case
      *> id: write-format-refusal-control
      *> rules: [SR-14.9.51.3-2, 2014-SR-14.9.47.2-2,
      *>     2002-SR-14.8.47.2-2, SR-14.9.51.3-3, 2014-SR-14.9.47.2-3,
      *>     2002-SR-14.8.47.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal twin of a WRITE in the wrong format for the
      *> organization of its file (ISO 14.9.51.3 SR2 and SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WFOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "C4WFOKS.dat".
           SELECT R ASSIGN TO "C4WFOKR.dat"
               ORGANIZATION IS RELATIVE.
           SELECT X ASSIGN TO "C4WFOKX.dat"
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
           WRITE X-REC.
           CLOSE S R X.
           DISPLAY "OK".
           STOP RUN.

      *>--- conformance-case
      *> id: write-before-after-refusal-control
      *> rules: [SR-14.9.51.3-17]
      *> accept: {from: 2023}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> The legal twin of BEFORE and AFTER with ADVANCING PAGE (ISO
      *> 14.9.51.3 SR17): a line count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WBAOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "C4WBAOKL.dat".
       DATA DIVISION.
       FILE SECTION.
       FD L LINAGE IS 20 LINES.
       01 L-REC PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT L.
           MOVE "AAAA" TO L-REC.
           WRITE L-REC BEFORE AFTER ADVANCING 2 LINES.
           CLOSE L.
           DISPLAY "OK".
           STOP RUN.

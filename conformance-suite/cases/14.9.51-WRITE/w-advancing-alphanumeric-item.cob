      *>--- conformance-case
      *> id: w-advancing-alphanumeric-item
      *> rules: [SR-14.9.51.3-14, 2014-SR-14.9.47.2-14,
      *>     2002-SR-14.8.47.2-14, 1985-SR-VII.4.7.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: write-advancing-refusal-control
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "Identifier-2 shall reference an integer data
      *> item." The marked line breaks it: identifier-2 is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WADX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "C4WADXP.dat".
           SELECT L ASSIGN TO "C4WADXL.dat".
       DATA DIVISION.
       FILE SECTION.
       FD P.
       01 P-REC PIC X(4).
       FD L LINAGE IS 20 LINES.
       01 L-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 NI PIC 9 VALUE 1.
       01 NV PIC 9V9 VALUE 1.5.
       01 XN PIC X VALUE "2".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT P L.
           MOVE "AAAA" TO P-REC L-REC.
           WRITE P-REC AFTER ADVANCING TOF.
<<         WRITE P-REC AFTER ADVANCING XN LINES.
           WRITE P-REC AFTER ADVANCING 1 LINES.
           WRITE L-REC AFTER ADVANCING PAGE
           END-WRITE.
           WRITE L-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE CONTINUE
           END-WRITE.
           WRITE L-REC AFTER ADVANCING 1 LINE
               NOT AT END-OF-PAGE CONTINUE
           END-WRITE.
           CLOSE P L.
           DISPLAY "OK".
           STOP RUN.

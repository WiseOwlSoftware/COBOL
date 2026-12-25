      *>--- conformance-case
      *> id: w-advancing-page-with-end-of-page
      *> rules: [SR-14.9.51.3-18, 2014-SR-14.9.47.2-17,
      *>     2002-SR-14.8.47.2-17, 1985-SR-VII.4.7.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: write-advancing-refusal-control
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "The phrases ADVANCING PAGE and END-OF-PAGE
      *> shall not both be specified in a single WRITE statement." The
      *> marked line breaks it: ADVANCING PAGE stands with END-OF-PAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WPEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "C4WPEPP.dat".
           SELECT L ASSIGN TO "C4WPEPL.dat".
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
           WRITE P-REC AFTER ADVANCING NI LINES.
           WRITE P-REC AFTER ADVANCING 1 LINES.
<<         WRITE L-REC AFTER ADVANCING PAGE
               AT END-OF-PAGE CONTINUE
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

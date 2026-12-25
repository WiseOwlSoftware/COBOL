      *>--- conformance-case
      *> id: write-advancing-refusal-control
      *> rules: [SR-14.9.51.3-13, 2014-SR-14.9.47.2-13,
      *>     2002-SR-14.8.47.2-13, SR-14.9.51.3-14,
      *>     2014-SR-14.9.47.2-14, 2002-SR-14.8.47.2-14,
      *>     SR-14.9.51.3-15, 2014-SR-14.9.47.2-15,
      *>     2002-SR-14.8.47.2-15, SR-14.9.51.3-18,
      *>     2014-SR-14.9.47.2-17, 2002-SR-14.8.47.2-17,
      *>     SR-14.9.51.3-19, 2014-SR-14.9.47.2-18,
      *>     2002-SR-14.8.47.2-18, 1985-SR-VII.4.7.3-3,
      *>     1985-SR-VII.4.7.3-4, 1985-SR-VII.4.7.3-5,
      *>     1985-SR-VII.4.7.3-8, 1985-SR-VII.4.7.3-7, FMT-14.9.51.2, 1985-FMT-VII.4.7.2]
      *> accept: {from: 85}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused ADVANCING and END-OF-PAGE forms
      *> of a WRITE statement (ISO 14.9.51.3 SR13 to SR19).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WADOK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "C4WADOKP.dat".
           SELECT L ASSIGN TO "C4WADOKL.dat".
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

      *>--- conformance-case
      *> id: 2014-SR-14_9_47_2-18-2
      *> rules: [SR-14.9.51.3-19, 2014-SR-14.9.47.2-18,
      *>     2002-SR-14.8.47.2-18, 1985-SR-VII.4.7.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: write-advancing-refusal-control
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.3: "If the END-OF-PAGE or the NOT END-OF-PAGE
      *> phrase is specified, the LINAGE clause shall be specified in
      *> the file description entry associated with the write file."
      *> The marked line breaks it: NOT END-OF-PAGE is specified and P
      *> has no LINAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WNOTEOP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "WNOTEOPP.dat".
           SELECT L ASSIGN TO "WNOTEOPL.dat".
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
<<         WRITE P-REC AFTER ADVANCING 1 LINE
               NOT AT END-OF-PAGE CONTINUE
           END-WRITE.
           CLOSE P L.
           DISPLAY "OK".
           STOP RUN.

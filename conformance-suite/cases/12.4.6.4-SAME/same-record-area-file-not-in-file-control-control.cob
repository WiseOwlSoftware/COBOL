      *>--- conformance-case
      *> id: same-record-area-file-not-in-file-control-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2,
      *>    2002-SR-12.3.6.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of same-record-area-file-not-in-file-control:
      *> the clause names F2, and the two files share the record area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMRNFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samrnf1.dat".
           SELECT F2 ASSIGN TO "samrnf2.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "SHARED" TO F1-REC
           DISPLAY F2-REC
           CLOSE F1
           STOP RUN.

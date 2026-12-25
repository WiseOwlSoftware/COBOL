      *>--- conformance-case
      *> id: same_record_area_of_two_files_neither_global
      *> rules: [SR-13.18.27.3-2, 2014-SR-13.18.27.2-2,
      *>    2002-SR-13.16.25.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of global-second-file-of-same-record-area: the
      *> same program with the violation removed (F2 is not global).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAGL2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "sragl2a.dat".
           SELECT F2 ASSIGN TO "sragl2b.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.

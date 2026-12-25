      *>--- conformance-case
      *> id: file-collating-second-name-no-key-control
      *> rules: [SR-12.4.5.7.3-4, 2014-SR-12.4.4.6.2-4,
      *>    2002-SR-12.3.4.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of file-collating-second-name-no-key:
      *> IDX-DATA is an alternate record key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLKEY2K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "COLKEY2K.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               ALTERNATE RECORD KEY IS IDX-DATA
               COLLATING SEQUENCE OF IDX-KEY IDX-DATA IS STD.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  IDX-KEY  PIC X.
           05  IDX-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.

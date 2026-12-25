      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-7-other-file-control
      *> rules: [2002-SR-14.8.37.2-7, 2014-SR-14.9.37.2-7,
      *>    SR-14.9.41.3-7]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> Control of 2002-SR-14_8_37_2-7-other-file: record-key-name-1 is
      *> named in the RECORD KEY clause of the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6ST7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STSRC7A.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KEY-1 SOURCE IS A1 A2.
           SELECT F2 ASSIGN TO "STSRC7B.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KEY-2 SOURCE IS B1 B2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 A1 PIC XX.
           05 A2 PIC XX.
       FD  F2.
       01  R2.
           05 B1 PIC XX.
           05 B2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           START F1 KEY IS = KEY-1
               INVALID KEY CONTINUE
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.

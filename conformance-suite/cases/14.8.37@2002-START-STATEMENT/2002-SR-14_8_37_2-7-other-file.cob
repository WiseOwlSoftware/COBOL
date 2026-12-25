      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-7-other-file
      *> rules: [2002-SR-14.8.37.2-7, 2014-SR-14.9.37.2-7,
      *>    SR-14.9.41.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_37_2-7-other-file-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.2 SR7: "Record-key-name-1 shall be specified with the
      *> SOURCE phrase in the RECORD KEY clause or in the ALTERNATE RECORD
      *> KEY clause in the file control entry for file-name-1." START F1
      *> names KEY-2, the record-key-name of F2, so WiseOwl refuses it with
      *> COBOL0862. The control is 2002-SR-14_8_37_2-7, which names its own
      *> file's record-key-name.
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
<<         START F1 KEY IS = KEY-2
               INVALID KEY CONTINUE
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.

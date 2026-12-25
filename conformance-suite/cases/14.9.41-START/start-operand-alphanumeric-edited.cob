      *>--- conformance-case
      *> id: start-operand-alphanumeric-edited
      *> rules: [SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6, 1985-SR-IX.4.7.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: start-operand-alphanumeric-edited-control
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR6 b) 2. Data-name-1 of the marked START
      *> statement begins at the leftmost character position of the
      *> record key and has its class and usage, and its category is
      *> alphanumeric-edited where the category of the key is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "strtae.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       01 IX-REC3.
          05 IX-NUM   PIC XXBX.
          05 IX-NTAIL PIC X(12).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
<<         START IXF KEY IS = IX-NUM
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.

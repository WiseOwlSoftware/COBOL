      *>--- conformance-case
      *> id: start-operand-alphanumeric-edited-control
      *> rules: [SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6, 1985-SR-IX.4.7.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *> requires: [A.3-23]
      *>---
      *> Control of start-operand-alphanumeric-edited: data-name-1 is of
      *> category alphanumeric.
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
          05 IX-NUM   PIC X(4).
          05 IX-NTAIL PIC X(12).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
           START IXF KEY IS = IX-NUM
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.

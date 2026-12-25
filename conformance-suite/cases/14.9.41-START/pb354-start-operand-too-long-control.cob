      *>--- conformance-case
      *> id: pb354-start-operand-too-long-control
      *> rules: [SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6, 1985-SR-IX.4.7.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb354-start-operand-too-long: data-name-1 is the
      *> record key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354LONG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354long.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       01 IX-REC2.
          05 IX-LONG PIC X(9).
          05 IX-LTL  PIC X(7).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
           START IXF KEY IS = IX-KEY
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.

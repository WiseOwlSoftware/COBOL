      *>--- conformance-case
      *> id: pb354-start-occurs-operand-indexed-control
      *> rules: [SR-14.9.41.3-4, 2014-SR-14.9.37.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb354-start-occurs-operand-indexed: data-name-1 is
      *> not subject to an OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354OCIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354ocix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY.
             10 IX-ELEM PIC X(3) OCCURS 2 TIMES.
          05 IX-DATA PIC X(10).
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

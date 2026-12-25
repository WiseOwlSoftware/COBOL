      *>--- conformance-case
      *> id: pb354-start-operand-class-mismatch-control
      *> rules: [SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6, 1985-SR-IX.4.7.3-4]
      *> accept: {from: 85}
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> Control of pb354-start-operand-class-mismatch: data-name-1 is
      *> the record key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354CLSM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354clsm.dat"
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
          05 IX-NUM   PIC 9(4) PACKED-DECIMAL.
          05 IX-NTAIL PIC X(13).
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

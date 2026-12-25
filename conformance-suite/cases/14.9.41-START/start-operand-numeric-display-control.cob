      *>--- conformance-case
      *> id: start-operand-numeric-display-control
      *> rules: [SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6, 1985-SR-IX.4.7.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *> requires: [A.3-23]
      *>---
      *> Control of start-operand-numeric-display: data-name-1 is an
      *> alphanumeric item, first a shorter one than the record key, then
      *> one of the same length: "Its length is not greater than the
      *> length of that record key" (§2023:14.9.41.3 SR6) allows both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "strtnc.dat"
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
       01 IX-REC4.
          05 IX-SAME  PIC X(6).
          05 IX-STAIL PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
           START IXF KEY IS = IX-NUM
               INVALID KEY CONTINUE
           END-START
           START IXF KEY IS = IX-SAME
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.

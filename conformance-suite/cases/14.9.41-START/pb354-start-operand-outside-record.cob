      *>--- conformance-case
      *> id: pb354-start-operand-outside-record
      *> rules: [SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6, 1985-SR-IX.4.7.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb354-start-operand-outside-record-control
      *> source-format: fixed
      *>---
      *> ISO 1989:2023 14.9.41.3 SR6 b) 1. - the operand's leftmost character position shall correspond to
      *> a record key's leftmost position "WITHIN A RECORD OF THE FILE". Nothing required that: the offset
      *> walk measured every operand inside its OWN topmost 01, so offset 0 in ANY 01 anywhere - a
      *> WORKING-STORAGE group included - collided with offset 0 in the record and bound as a generic key.
      *> WS-PART is not in a record of IXF and shall be rejected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354WSOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354wsop.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-OUTSIDE.
          05 WS-PART   PIC X(4).
          05 WS-FILLER PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
<<         START IXF KEY IS = WS-PART
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.

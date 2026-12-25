      *>--- conformance-case
      *> id: indexed-assign-to-two-operands-85
      *> rules: [1985-FMT-IX.2.3.2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it relies on the content of the ASSIGN clause:
      *>   "The meaning and rules for the allowable content of
      *>   implementor-name-1 and the value of literal-1 are defined by
      *>   the implementor." (§1985:IX.2.3.3 SR3)
      *> §1985:IX.2.3.2: the ASSIGN clause of an indexed file takes one
      *> or more operands. The implementor-name DISK and a literal are
      *> the two operands here; the file is written and read by its
      *> key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXASGN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO DISK "IXASGN2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY PIC X(3).
           05  IX-DATA PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "K02TWO" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "K01ONE" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE IXF.
           OPEN INPUT IXF.
           MOVE "K02XXX" TO IX-REC.
           READ IXF INVALID KEY DISPLAY "BAD READ".
           DISPLAY IX-REC.
           CLOSE IXF.
           STOP RUN.

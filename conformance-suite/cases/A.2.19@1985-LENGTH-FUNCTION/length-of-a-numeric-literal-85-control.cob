      *>--- conformance-case
      *> id: length-of-a-numeric-literal-85-control
      *> rules: [1989-AR-A.2.19.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of length-of-a-numeric-literal-85.
      *> §1989:A.2.19.3 AR1: "Argument-1 may be a nonnumeric literal or
      *> a data item of any class or category." "5" is a
      *> nonnumeric literal of one character position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENNL85C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LEN  PIC 9.
       01  WS-LEN-X REDEFINES WS-LEN PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-LEN = FUNCTION LENGTH ("5").
           DISPLAY "LENGTH " WS-LEN-X.
           STOP RUN.

      *>--- conformance-case
      *> id: pb1173-sort-file-key-pointer
      *> rules: [SR-14.9.40.3-6, 2002-SR-14.8.36.2-6,
      *>    2014-SR-14.9.36.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-file-key-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 c) (§2014:14.9.36.2, §2002:14.8.36.2):
      *> "Key data items shall not be of the class boolean,
      *> message-tag, object, or pointer." (The older texts have no
      *> class message-tag.) The key SPR is of class pointer. A level 1
      *> item is the one place where a sort file may have a pointer.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fp.tmp".
           SELECT IN1 ASSIGN TO "pb1173fpi.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SPR USAGE POINTER.
       01 SPK PIC 9(8).
       FD IN1.
       01 IR PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IN1
           CLOSE IN1
<<         SORT SW ASCENDING KEY SPR USING IN1
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "OK"
           STOP RUN.
       OUT-P.
           DISPLAY "OUTPUT PROCEDURE".

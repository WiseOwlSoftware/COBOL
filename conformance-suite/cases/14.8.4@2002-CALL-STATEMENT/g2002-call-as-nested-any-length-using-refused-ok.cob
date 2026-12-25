      *>--- conformance-case
      *> id: g2002-call-as-nested-any-length-using-refused-ok
      *> rules: [2002-SR-14.8.4.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2002-call-as-nested-any-length-using-refused:
      *> identifier-2 is described PIC X(6), and the formal parameter
      *> of the program it is passed to is ANY LENGTH, so its length is
      *> that of the argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALUCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
           CALL "G2ALUCA" AS NESTED USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALUCA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(6).
       PROCEDURE DIVISION USING LA.
           CALL "G2ALUCB" AS NESTED USING LA
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALUCB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LB.
           DISPLAY "[" LB "]"
           EXIT PROGRAM.
       END PROGRAM G2ALUCB.
       END PROGRAM G2ALUCA.
       END PROGRAM G2ALUCM.

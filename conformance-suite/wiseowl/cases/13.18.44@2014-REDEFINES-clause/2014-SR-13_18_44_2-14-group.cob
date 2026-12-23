      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-14-group
      *> rules: [2014-SR-13.18.44.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR14: a refusal
      *> pinned by the words of the message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 G1.
             10 A PIC X(2).
          05 E REDEFINES G1 PIC X(2).
       01 S TYPE ST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.

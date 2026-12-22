      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-12-strong
      *> rules: [2014-SR-13.18.44.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR12: a refusal
      *> pinned by the words of the message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12STS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 G1.
             10 A PIC X(2).
          05 G2 REDEFINES G1.
             10 B PIC X(2).
       01 S TYPE ST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.

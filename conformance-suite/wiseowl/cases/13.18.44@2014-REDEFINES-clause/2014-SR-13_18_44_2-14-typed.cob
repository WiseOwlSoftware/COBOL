      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-14-typed
      *> rules: [2014-SR-13.18.44.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR14: a refusal
      *> pinned by the words of the message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R38STRONGTGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 F1 PIC X(2).
       01 W TYPE ST.
       01 V REDEFINES W PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ab" TO F1 OF W.
           DISPLAY V.
           STOP RUN.

      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-14-object
      *> rules: [2014-SR-13.18.44.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR14: a refusal
      *> pinned by the words of the message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-O USAGE OBJECT REFERENCE.
       01 WS-A REDEFINES WS-O PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.

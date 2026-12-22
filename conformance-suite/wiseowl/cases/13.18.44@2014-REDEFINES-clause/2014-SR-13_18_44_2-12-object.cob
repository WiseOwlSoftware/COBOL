      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-12-object
      *> rules: [2014-SR-13.18.44.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR12: a refusal
      *> pinned by the words of the message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12OBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(8).
       01 WS-O REDEFINES WS-A USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.

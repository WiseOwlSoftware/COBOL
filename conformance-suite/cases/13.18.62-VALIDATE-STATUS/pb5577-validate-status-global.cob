      *>--- conformance-case
      *> id: pb5577-validate-status-global
      *> rules: [SR-13.18.62.3-8, 2014-SR-13.18.62.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR8: "If identifier-2 references a global
      *> name, the subject of the entry shall be global." A is a global
      *> name (REC is GLOBAL) and M is not. (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSGLOBAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC GLOBAL.
          05 A PIC 9.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.

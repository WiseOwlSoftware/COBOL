      *>--- conformance-case
      *> id: c13d-vstat-global-subject-not-global
      *> rules: [SR-13.18.62.3-8, 2014-SR-13.18.62.2-8,
      *>     2002-SR-13.16.60.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-global-subject-not-global-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR8: where identifier-2 references a global
      *> name, the subject of the entry shall be global.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D478.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R GLOBAL.
           05 A PIC 9.
       01  S PIC 9 GLOBAL.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             A.
       01  B PIC 9.
       PROCEDURE DIVISION.
           VALIDATE R B
           DISPLAY "OK"
           STOP RUN.

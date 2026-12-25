      *>--- conformance-case
      *> id: dde-sign-with-a-locale-picture-ok
      *> rules: [2002-SR-13.14.2-17, 2014-SR-13.16.2-19, SR-13.16.3-19]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of dde-sign-with-a-locale-picture:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDELOCSG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC +ZZZ9.99 LOCALE SIZE IS 14.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.

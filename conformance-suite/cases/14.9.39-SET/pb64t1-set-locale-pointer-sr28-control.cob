      *>--- conformance-case
      *> id: pb64t1-set-locale-pointer-sr28-control
      *> rules: [SR-14.9.39.3-28, 2014-SR-14.9.35.2-28,
      *>    2002-SR-14.8.35.2-27]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> Control of pb64t1-set-locale-pointer-sr28: identifier-11 is a
      *> data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SR28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L USAGE POINTER.
       PROCEDURE DIVISION.
           SET WS-L TO LOCALE LC_ALL.
           DISPLAY "DONE"
           STOP RUN.

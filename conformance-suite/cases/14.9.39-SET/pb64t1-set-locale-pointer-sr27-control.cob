      *>--- conformance-case
      *> id: pb64t1-set-locale-pointer-sr27-control
      *> rules: [SR-14.9.39.3-27, 2014-SR-14.9.35.2-27,
      *>    2002-SR-14.8.35.2-26]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> Control of pb64t1-set-locale-pointer-sr27: identifier-10 is a
      *> data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SR27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N USAGE POINTER.
       PROCEDURE DIVISION.
           SET WS-N TO LOCALE LC_ALL.
           SET LOCALE LC_ALL TO WS-N.
           DISPLAY "DONE"
           STOP RUN.

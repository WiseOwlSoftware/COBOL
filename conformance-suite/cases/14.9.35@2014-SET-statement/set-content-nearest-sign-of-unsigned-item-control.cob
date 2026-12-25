      *>--- conformance-case
      *> id: set-content-nearest-sign-of-unsigned-item-control
      *> rules: [2014-SR-14.9.35.2-31]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> Control of set-content-nearest-sign-of-unsigned-item: the SIGN
      *> phrase is not specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF U TO NEAREST-TO-ZERO
           DISPLAY "DONE".
           STOP RUN.

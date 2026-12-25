      *>--- conformance-case
      *> id: initialize-renames-item-control
      *> rules: [2002-SR-14.8.19.2-4, 2014-SR-14.9.19.2-4,
      *>    SR-14.9.20.3-5, 1985-SR-VI.6.17.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> initialize-renames-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 N PIC 9(4) VALUE 1.
          05 A PIC X(4) VALUE "ABCD".
          66 R66 RENAMES N THRU A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE REC.
           DISPLAY "DONE".
           STOP RUN.

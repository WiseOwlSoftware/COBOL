      *>--- conformance-case
      *> id: initialize-renames-item
      *> rules: [2002-SR-14.8.19.2-4, 2014-SR-14.9.19.2-4,
      *>    SR-14.9.20.3-5, 1985-SR-VI.6.17.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: initialize-renames-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 N PIC 9(4) VALUE 1.
          05 A PIC X(4) VALUE "ABCD".
          66 R66 RENAMES N THRU A.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE R66.
           DISPLAY "DONE".
           STOP RUN.

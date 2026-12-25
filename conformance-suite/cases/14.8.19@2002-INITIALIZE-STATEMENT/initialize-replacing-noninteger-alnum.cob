      *>--- conformance-case
      *> id: initialize-replacing-noninteger-alnum
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4, 1985-SR-VI.6.17.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: initialize-replacing-noninteger-alnum-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A-FLD PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INITIALIZE GRP REPLACING ALPHANUMERIC DATA BY 1.5.
           DISPLAY A-FLD.
           STOP RUN.

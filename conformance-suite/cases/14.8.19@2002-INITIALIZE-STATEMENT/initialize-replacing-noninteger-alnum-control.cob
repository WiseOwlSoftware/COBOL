      *>--- conformance-case
      *> id: initialize-replacing-noninteger-alnum-control
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4, 1985-SR-VI.6.17.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> initialize-replacing-noninteger-alnum:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREPN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A-FLD PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE GRP REPLACING ALPHANUMERIC DATA BY "QQ".
           DISPLAY A-FLD.
           STOP RUN.

      *>--- conformance-case
      *> id: pb7806-strong-group-ordering-cites-2002-control
      *> rules: [2002-SR-8.8.4.1.1.2-4, 2014-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7806-strong-group-ordering-cites-2002:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806G-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P-T TYPEDEF STRONG.
          05 PX USAGE POINTER.
       01 T1 TYPE P-T.
       01 T2 TYPE P-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF T1 = T2 DISPLAY "GT" ELSE DISPLAY "LE" END-IF
           STOP RUN.

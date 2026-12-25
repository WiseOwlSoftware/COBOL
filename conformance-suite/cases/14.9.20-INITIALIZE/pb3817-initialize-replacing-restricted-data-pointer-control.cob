*>--- conformance-case
*> id: pb3817-initialize-replacing-restricted-data-pointer-control
*> rules: [SR-14.9.20.3-4, GR-14.9.20.4-4, GR-13.18.60.4-23,
*>    SR-14.9.39.3-19, 2014-SR-14.9.19.2-3, 2014-GR-13.18.60.3-22,
*>    2002-SR-14.8.19.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb3817-initialize-replacing-restricted-data-pointer:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3817N3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-A PIC X(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TT.
       01 PR TYPE PTR-T.
       01 PU USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE PR REPLACING DATA-POINTER DATA BY PR
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB3817N3-C.

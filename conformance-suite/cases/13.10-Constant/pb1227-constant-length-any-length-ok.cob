*>--- conformance-case
*> id: pb1227-constant-length-any-length-ok
*> rules: [2002-SR-13.9.2-10, 2014-SR-13.10.2-10, SR-13.10.3-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1227-constant-length-any-length:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227LOUTER-C.
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227LINNER-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       01 K CONSTANT AS LENGTH OF L.
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB1227LINNER-C.
       END PROGRAM PB1227LOUTER-C.

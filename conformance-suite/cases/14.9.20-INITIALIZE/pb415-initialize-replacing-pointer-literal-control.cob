*>--- conformance-case
*> id: pb415-initialize-replacing-pointer-literal-control
*> rules: [SR-14.9.20.3-3, 2014-SR-14.9.19.2-2, 2002-SR-14.8.19.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb415-initialize-replacing-pointer-literal:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415NLIT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE P1 REPLACING DATA-POINTER DATA BY P2.
           DISPLAY "OK"
           STOP RUN.

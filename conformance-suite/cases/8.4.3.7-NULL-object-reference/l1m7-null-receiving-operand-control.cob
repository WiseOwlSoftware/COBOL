*>--- conformance-case
*> id: l1m7-null-receiving-operand-control
*> rules: [SR-8.4.3.7.3-1, 2002-SR-8.4.2.7.2-1,
*>    2014-SR-8.4.2.7.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> l1m7-null-receiving-operand:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7NUL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           SET OR1 TO NULL
            DISPLAY "OK"
           STOP RUN.
       END PROGRAM L1M7NUL-C.

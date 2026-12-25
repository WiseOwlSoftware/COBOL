*>--- conformance-case
*> id: l1c23-program-address-zero-length-literal-control
*> rules: [SR-8.4.3.13.3-2, 2014-SR-8.4.2.13.2-2,
*>    2002-SR-8.4.2.12.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> l1c23-program-address-zero-length-literal:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23E-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
    SET PP TO ADDRESS OF PROGRAM "L1C23F"
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM L1C23E-C.

*>--- conformance-case
*> id: pb521-property-with-based-ok
*> rules: [2002-SR-13.14.2-19, 2014-SR-13.16.2-21, SR-13.16.3-21]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb521-property-with-based:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB521NB-C.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB521NB-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB521CB-C.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PB PIC X(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB521CB-C.

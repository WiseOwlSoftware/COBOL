*>--- conformance-case
*> id: pb521-property-with-typedef-ok
*> rules: [2002-SR-13.14.2-19, 2014-SR-13.16.2-21, SR-13.16.3-21]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb521-property-with-typedef:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB521NT-C.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB521NT-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB521CT-C.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT PIC X(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB521CT-C.

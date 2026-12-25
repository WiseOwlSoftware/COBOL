*>--- conformance-case
*> id: pb7724-invoke-zero-length-method-name-control
*> rules: [SR-14.9.23.3-2, 2014-SR-14.9.22.2-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of
*> pb7724-invoke-zero-length-method-name:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724IV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O "NEW"
           END-IF.
           DISPLAY "OK"
           STOP RUN.

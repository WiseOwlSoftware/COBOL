*>--- conformance-case
*> id: pb759-expands-parameter-count-control
*> rules: [2002-GR-12.2.7.3-5, 2014-GR-12.3.7.3-5, GR-12.3.8.4-5]
*> accept: {from: 2002}
*> requires: [A.4.10]
*> source-format: free
*>---
*> The control of pb759-expands-parameter-count: the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB759NCBOX.
       END CLASS PB759NCBOX.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759NCHOLD USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS PB759NCHOLD.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB759NC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB759NCBOX
           CLASS PB759NCHOLD
           CLASS PB759NCHB EXPANDS PB759NCHOLD USING PB759NCBOX.
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM PB759NC.

*>--- conformance-case
*> id: pb759-expands-parameter-count
*> rules: [2002-GR-12.2.7.3-5, 2014-GR-12.3.7.3-5, GR-12.3.8.4-5]
*> flag: {kind: syntax, at: {from: 2002}, why: "The rule counts the parameters two places of the
*>    source text write"}
*> control: pb759-expands-parameter-count-control
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2002:12.2.7.3 GR5: "The number of parameters in the USING phrase of the EXPANDS phrase of the
*> class-specifier shall be the same as the number of parameters in the USING clause of the CLASS-ID
*> paragraph of class-name-2." PB759NCHOLD has one parameter and the specifier gives two. The
*> control gives one.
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
           CLASS PB759NCHB EXPANDS PB759NCHOLD USING PB759NCBOX PB759NCBOX. *> <<
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM PB759NC.

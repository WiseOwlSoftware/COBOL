*>--- conformance-case
*> id: pb110-symbolic-locale-alphabet-control
*> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16, 2002-SR-12.2.6.2-16]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> The control of pb110-symbolic-locale-alphabet: the same
*> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110SLAK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE
           SYMBOLIC CHARACTERS S1 IS 5.
       PROCEDURE DIVISION.
           STOP RUN.

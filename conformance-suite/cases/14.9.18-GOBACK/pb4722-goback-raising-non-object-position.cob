*>--- conformance-case
*> id: pb4722-goback-raising-non-object-position
*> rules: [SR-14.9.18.3-4, 2014-SR-14.9.17.2-4]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 14.9.18.3 SR4 - GOBACK RAISING identifier-1 shall be an object reference; the refusal
      *> (COBOL4211) is reported at identifier-1 (kb/Work PB4722), not at the GOBACK keyword.
      *> The statement below is at line 17, its keyword at column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK RAISING X.

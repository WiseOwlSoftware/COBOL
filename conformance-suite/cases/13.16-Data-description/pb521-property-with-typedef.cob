*>--- conformance-case
*> id: pb521-property-with-typedef
*> rules: [2002-SR-13.14.2-19, 2014-SR-13.16.2-21, SR-13.16.3-21]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb521-property-with-typedef-ok
*> source-format: free
*>---
      *> kb/Work PB521 -- ISO 13.16.3 SR21 b): the PROPERTY clause shall not be specified in the same data
      *> description entry as a TYPEDEF clause.  The property roster searched Roots for its subject, and a
      *> TYPEDEF entry is a template kept OFF Roots, so the subject was null and the entry was skipped as
      *> "already diagnosed" -- when nothing had diagnosed it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB521NT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB521NT.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB521CT.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT TYPEDEF PIC X(4) PROPERTY.  *> <<
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB521CT.

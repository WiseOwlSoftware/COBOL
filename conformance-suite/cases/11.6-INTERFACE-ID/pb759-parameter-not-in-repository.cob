*>--- conformance-case
*> id: pb759-parameter-not-in-repository
*> rules: [SR-11.6.3-4, 2014-SR-11.6.2-4, 2002-SR-11.5.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb759-parameter-not-in-repository-control
*> requires: [A.4.10]
*> source-format: free
*>---
      *> kb/Work PB759 -- ISO 11.6.3 SR4: "Parameter-name-1 shall be a name specified in a class-specifier or
      *> an interface-specifier in the REPOSITORY paragraph of this interface definition."  PB759NRI's USING
      *> clause names T, and the interface has no REPOSITORY paragraph at all -> COBOL2239.  Diagnosed on
      *> the definition itself, although nothing expands it: every expansion would inherit the defect.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB759NRI USING T. *> <<
       END INTERFACE PB759NRI.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB759NR.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB759NR.

*>--- conformance-case
*> id: g2002-prototype-special-names-class
*> rules: [SR-10.6.2-4, 2014-SR-10.6.2-4, 2002-SR-10.5.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-prototype-special-names-class-control
*> source-format: free
*>---
*> §2023:10.6.2 SR4 - "The only clauses that may be specified in the SPECIAL-NAMES paragraph are":
*> the prototype has a CLASS clause, which the list does not name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRANB IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS CL IS "A" THRU "C". *> <<
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM PRANB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRANMB.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PRANMB.

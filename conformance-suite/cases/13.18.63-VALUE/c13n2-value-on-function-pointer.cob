      *>--- conformance-case
      *> id: c13n2-value-on-function-pointer
      *> rules: [SR-13.18.63.3-9]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13n2-value-on-function-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR9: "The VALUE clause shall not be specified if
      *> a USAGE clause with a phrase of FUNCTION-POINTER, MESSAGE-TAG,
      *> OBJECT-REFERENCE, or PROGRAM-POINTER is also specified."
      *> The phrase is FUNCTION-POINTER.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2VFQ IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION C13N2VFQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2VFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2VFQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 P USAGE FUNCTION-POINTER TO C13N2VFQ VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM C13N2VFM.

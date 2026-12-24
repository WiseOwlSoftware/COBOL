      *>--- conformance-case
      *> id: c13n2-value-on-program-pointer
      *> rules: [SR-13.18.63.3-9, SR-13.16.3-10, 2014-SR-13.16.2-10]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13n2-value-on-program-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR9: "The VALUE clause shall not be specified if
      *> a USAGE clause with a phrase of FUNCTION-POINTER, MESSAGE-TAG,
      *> OBJECT-REFERENCE, or PROGRAM-POINTER is also specified."
      *> This leg: a program-pointer with a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C29B7C5E6F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 P USAGE PROGRAM-POINTER VALUE NULL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.

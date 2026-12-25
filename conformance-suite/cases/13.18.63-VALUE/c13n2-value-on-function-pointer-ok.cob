      *>--- conformance-case
      *> id: c13n2-value-on-function-pointer-ok
      *> rules: [SR-13.18.63.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-on-function-pointer: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2VFQK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION C13N2VFQK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2VFMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2VFQK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE FUNCTION-POINTER TO C13N2VFQK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM C13N2VFMK.

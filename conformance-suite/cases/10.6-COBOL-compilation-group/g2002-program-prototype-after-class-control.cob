      *>--- conformance-case
      *> id: g2002-program-prototype-after-class-control
      *> rules: [SR-10.6.2-1, 2014-SR-10.6.2-1, 2002-SR-10.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-program-prototype-after-class:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRLPTBK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION USING R.
       END PROGRAM PRLPTBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRLMNBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PRLMNBK.

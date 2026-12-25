      *>--- conformance-case
      *> id: g2002-end-class-other-name-control
      *> rules: [SR-10.7.3-4, 2014-SR-10.7.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of g2002-end-class-other-name:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. ENDCLABK.
       END CLASS ENDCLABK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDCLMBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM ENDCLMBK.

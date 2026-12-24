      *>--- conformance-case
      *> id: g2mid06-interface-prototype-same-name-control
      *> rules: [2002-SR-11.6.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2mid06-interface-prototype-same-name:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2MIDIK.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
       END METHOD M.
       END INTERFACE G2MIDIK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2MIDJK INHERITS FROM G2MIDIK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE G2MIDIK.
       PROCEDURE DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X.
       PROCEDURE DIVISION USING P.
       END METHOD N.
       END INTERFACE G2MIDJK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MIDJMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2MIDJMK.

      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-1-differ-expands
      *> rules: [2014-SR-12.3.7.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR1: two specifiers of one class name that expand
      *> with different actual parameters. COBOL2240 (§2014:9.3.12) is
      *> reported at the same specifier, so the message is pinned.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021A.
       END CLASS S021A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021B.
       END CLASS S021B.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021HOLD USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS S021HOLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021A
           CLASS S021B
           CLASS S021HOLD
           CLASS S021H EXPANDS S021HOLD USING S021A
           CLASS S021H EXPANDS S021HOLD USING S021B.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021X.

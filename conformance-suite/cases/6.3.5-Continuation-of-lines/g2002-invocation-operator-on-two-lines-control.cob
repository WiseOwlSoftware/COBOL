      *>--- conformance-case
      *> id: g2002-invocation-operator-on-two-lines-control
      *> rules: [SR-6.3.5-p6, 2014-SR-6.3.4-p7, 2002-SR-6.2.4-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-invocation-operator-on-two-lines:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. SPLOPCBK.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE "OK" TO R.
       END METHOD GETIT.
       END FACTORY.
       END CLASS SPLOPCBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLOPMBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SPLOPCBK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       01 L PIC X(60).
       PROCEDURE DIVISION.
           MOVE SPLOPCBK :: "GETIT" TO W
           MOVE "AB                                                     
<<    -    "CD" TO L
           DISPLAY W
           STOP RUN.
       END PROGRAM SPLOPMBK.

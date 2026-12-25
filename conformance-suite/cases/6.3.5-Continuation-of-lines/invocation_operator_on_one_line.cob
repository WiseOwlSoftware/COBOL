      *>--- conformance-case
      *> id: invocation_operator_on_one_line
      *> rules: [SR-6.3.5-p6, 2014-SR-6.3.4-p7, 2002-SR-6.2.4-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 p6: both colons of the invocation operator stand on
      *> one line. The marked line has the fixed continuation indicator
      *> too, and brings the period of the sentence. The method returns
      *> TAG.
      *> The control of invocation-operator-on-two-lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVONEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE INVONEC :: "TAG" TO W
<<    -    .
           DISPLAY W.
           STOP RUN.
       END PROGRAM INVONE.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVONEC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
       M-P.
           MOVE "TAG" TO R.
       END METHOD TAG.
       END FACTORY.
       END CLASS INVONEC.

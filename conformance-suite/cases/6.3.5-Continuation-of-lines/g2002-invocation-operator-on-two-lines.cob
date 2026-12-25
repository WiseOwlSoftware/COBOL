      *>--- conformance-case
      *> id: g2002-invocation-operator-on-two-lines
      *> rules: [SR-6.3.5-p6, 2014-SR-6.3.4-p7, 2002-SR-6.2.4-p7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-invocation-operator-on-two-lines-control
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 p6 - "All characters forming an invocation operator
      *> shall be specified on the same line": the two colons stand on
      *> two lines. The control marks a line of a literal continued by
      *> the fixed continuation indicator, which is obsolete at 2023 and
      *> which the test uses too.
       IDENTIFICATION DIVISION.
       CLASS-ID. SPLOPCB.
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
       END CLASS SPLOPCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLOPMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SPLOPCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       01 L PIC X(60).
       PROCEDURE DIVISION.
           MOVE SPLOPCB :
<<    -    : "GETIT" TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM SPLOPMB.

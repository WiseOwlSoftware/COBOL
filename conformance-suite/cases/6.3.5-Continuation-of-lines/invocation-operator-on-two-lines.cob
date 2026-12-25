      *>--- conformance-case
      *> id: invocation-operator-on-two-lines
      *> rules: [SR-6.3.5-p6, 2014-SR-6.3.4-p7, 2002-SR-6.2.4-p7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invocation_operator_on_one_line
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 p6: "All characters forming an invocation operator
      *> shall be specified on the same line." The second colon stands
      *> on the marked line.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVTWOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE INVTWOC :
<<    -    : "TAG" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM INVTWO.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVTWOC INHERITS FROM BASE.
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
       END CLASS INVTWOC.

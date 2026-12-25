      *>--- conformance-case
      *> id: invocation-operator-not-followed-by-a-space
      *> rules: [SR-8.7.4-p1, 2002-SR-8.7.4-p1, 2014-SR-8.7.4-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invocation-operator-not-followed-by-a-space-control
      *>---
      *> §2002:8.7.4 p1: the invocation operator "shall be immediately
      *> preceded and followed by a separator space". On the marked line
      *> a space precedes it and none follows it. The method is named by
      *> a constant-name, because the quotation mark of a literal would
      *> need the space by a rule of its own.
       IDENTIFICATION DIVISION.
       CLASS-ID. IOPC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
       END METHOD GETV.
       END FACTORY.
       END CLASS IOPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IOPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CN CONSTANT AS "GETV".
       01 X PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE IOPC ::CN TO X.
           DISPLAY X.
           STOP RUN.
       END PROGRAM IOPM.

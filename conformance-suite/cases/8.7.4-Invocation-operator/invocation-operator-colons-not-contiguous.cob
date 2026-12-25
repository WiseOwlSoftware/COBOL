      *>--- conformance-case
      *> id: invocation-operator-colons-not-contiguous
      *> rules: [SR-8.7.4-p1, 2014-SR-8.7.4-p1, 2002-SR-8.7.4-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_7_4-p1-control
      *> source-format: fixed
      *>---
      *> §2023:8.7.4, §2014:8.7.4, §2002:8.7.4: "The invocation
      *> operator is the two contiguous COBOL characters '::', which
      *> shall be immediately preceded and followed by a separator
      *> space."
      *> On the marked line a space stands before, between and after
      *> the two colons, so they are not contiguous and are no
      *> operator. Fails if the operator is read as two separate
      *> colons.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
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
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(2).
       PROCEDURE DIVISION.
<<         MOVE C1 : : "GETV" TO X
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM P1.

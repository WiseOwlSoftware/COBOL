      *>--- conformance-case
      *> id: l1-invoke-byref-constant-record-control
      *> rules: [SR-14.9.23.3-20, 2014-SR-14.9.22.2-20]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of l1-invoke-byref-constant-record:
      *> the same program with K a record that may receive. The method
      *> gives KA the value ZZZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV20RO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1IV20RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
<<         INVOKE L1IV20RC "PUT" USING BY REFERENCE KA
           DISPLAY KA
           STOP RUN.
       END PROGRAM L1IV20RO.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1IV20RC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       PROCEDURE DIVISION USING L-A.
       P-MAIN.
           MOVE "ZZZZ" TO L-A.
       END METHOD PUT.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1IV20RC.

      *>--- conformance-case
      *> id: l1-invoke-returning-constant-record-control
      *> rules: [SR-14.9.23.3-22, 2014-SR-14.9.22.2-22]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of l1-invoke-returning-constant-record:
      *> the same program with K a record that may receive. The method
      *> gives KA the value ZZZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV22RO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1IV22RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
<<         INVOKE L1IV22RC "FETCHR" RETURNING KA
           DISPLAY KA
           STOP RUN.
       END PROGRAM L1IV22RO.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1IV22RC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FETCHR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC X(4).
       PROCEDURE DIVISION RETURNING L-R.
       P-MAIN.
           MOVE "ZZZZ" TO L-R.
       END METHOD FETCHR.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1IV22RC.

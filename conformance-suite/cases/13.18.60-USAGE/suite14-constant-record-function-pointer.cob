      *>--- conformance-case
      *> id: suite14-constant-record-function-pointer
      *> rules: [SR-13.18.60.3-4, 2014-SR-13.18.60.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_constant_record_usages
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR4: "shall not be specified in a data item
      *> described with the CONSTANT RECORD clause, or in any item
      *> subordinate to a data item described with the CONSTANT RECORD
      *> clause"
      *> An item subordinate to the constant record has the usage
      *> FUNCTION-POINTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1F5C0OR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION CF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 K-A PIC X VALUE "A".
<<        05 K-P USAGE FUNCTION-POINTER TO CF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY K-A
           STOP RUN.
       END PROGRAM W1F5C0OR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. CF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION RETURNING L.
       F-P.
           MOVE "X" TO L
           GOBACK.
       END FUNCTION CF.

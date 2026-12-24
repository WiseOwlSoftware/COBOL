      *>--- conformance-case
      *> id: suite14_constant_record_usages
      *> rules: [SR-13.18.60.3-4, 2014-SR-13.18.60.2-4,
      *>    DOC-A.3-15]
      *> accept: {from: 2014}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR4: "shall not be specified in a data item
      *> described with the CONSTANT RECORD clause, or in any item
      *> subordinate to a data item described with the CONSTANT RECORD
      *> clause"
      *> A constant record may hold items of the usages display and
      *> binary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1EG1T6V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 K-A PIC X VALUE "A".
          05 K-B PIC 99 USAGE BINARY VALUE 7.
       01 E PIC 9/.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE K-B TO E
           DISPLAY K-A E
           STOP RUN.

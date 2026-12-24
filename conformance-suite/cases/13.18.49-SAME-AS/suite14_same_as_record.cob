      *>--- conformance-case
      *> id: suite14_same_as_record
      *> rules: [SR-13.18.49.3-10, 2014-SR-13.18.49.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.49.2 SR10: "The description of data-name-1 shall
      *> not contain a CONSTANT RECORD clause."
      *> SAME AS names a record without the CONSTANT RECORD clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1NSG8KK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 T-A PIC X(2) VALUE "AB".
       01 S SAME AS T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "CD" TO S
           DISPLAY T-A OF T T-A OF S
           STOP RUN.

      *>--- conformance-case
      *> id: suite14_returning_item_redefined_later
      *> rules: [SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.2.2 SR5: "Data-name-2 shall be defined as a level 01
      *> entry or level 77 entry in the linkage section."
      *> §2014:14.2.2 SR5: "A data item defined subsequently in the
      *> linkage section may specify REDEFINES data-name-2."
      *> A later linkage item redefines the returning item, which the
      *> note to the rule permits; the value stored through it is
      *> returned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1TZUSRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W1TZUSRSN" AS NESTED RETURNING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1TZUSRSN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L.
          05 L2-A PIC XX.
          05 L2-B PIC XX.
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE "MN" TO L2-A
           MOVE "OP" TO L2-B
           GOBACK.
       END PROGRAM W1TZUSRSN.
       END PROGRAM W1TZUSRS.

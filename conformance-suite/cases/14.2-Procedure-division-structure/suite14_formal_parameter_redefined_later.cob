      *>--- conformance-case
      *> id: suite14_formal_parameter_redefined_later
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2002-SR-14.1.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.2.2 SR1: "Data-name-1 shall be defined as a level 01
      *> entry or a level 77 entry in the linkage section."
      *> §2014:14.2.2 SR1: "A data item defined subsequently in the
      *> linkage section may specify REDEFINES data-name-1."
      *> A later linkage item redefines the formal parameter, which the
      *> note to the rule permits; the redefinition reads and changes
      *> the storage of the argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6MZ16D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W6MZ16DN" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6MZ16DN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L.
          05 L2-A PIC XX.
          05 L2-B PIC XX.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L2-B
           MOVE "YZ" TO L2-A
           GOBACK.
       END PROGRAM W6MZ16DN.
       END PROGRAM W6MZ16D.

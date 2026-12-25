      *>--- conformance-case
      *> id: strong14_validate_of_an_item_that_is_not_finite
      *> rules: [GR-14.6.13.2-3, 2014-GR-14.6.12.2-3]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-46, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.2 GR3: EC-DATA-NOT-FINITE is set to exist when
      *> the sending item holds infinity or not-a-number "except in the
      *> following circumstances: ... a sending item is processed in a
      *> VALIDATE statement." The VALIDATE of the item that holds
      *> infinity runs no procedure; the MOVE of the same item to a
      *> numeric item runs it, which shows that the check is on.
       >>TURN EC-DATA-NOT-FINITE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64.
       01 N PIC S9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
       D-1-P.
           DISPLAY "  EC-DATA-NOT-FINITE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET CONTENT OF F TO FLOAT-INFINITY
           DISPLAY "VALIDATE"
           VALIDATE F
           DISPLAY "MOVE"
           MOVE F TO N
           DISPLAY "DONE"
           STOP RUN.

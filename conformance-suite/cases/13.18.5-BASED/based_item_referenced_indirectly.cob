      *>--- conformance-case
      *> id: based_item_referenced_indirectly
      *> rules: [GR-13.18.5.4-3, 2014-GR-13.18.5.3-3,
      *>    2002-GR-13.16.5.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:13.18.5.4 GR3 (§2014:13.18.5.3 GR3, §2002:13.16.5.3
      *> GR3): "If the subject of the entry or any item subordinate to
      *> it is referenced directly or indirectly while its address is
      *> NULL, the EC-DATA-PTR-NULL exception condition is set to
      *> exist." The program names neither G nor A nor B. The
      *> condition-name A-ON refers to the content of A, and R renames A
      *> through B. With the address of V, "ONVV", A-ON is true and R
      *> has the content of V.
      *> Fails if the address is tested only where the item itself is
      *> named: HANDLED is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P31BI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "WWWW".
       01 V PIC X(4) VALUE "ONVV".
       01 G BASED.
          05 A PIC X(2).
             88 A-ON VALUE "ON".
          05 B PIC X(2).
       66 R RENAMES A THRU B.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       H-P.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
           DISPLAY "CONDITION-NAME"
           PERFORM TEST-P
           DISPLAY "RENAMES"
           PERFORM MOVE-P
           SET ADDRESS OF G TO ADDRESS OF V
           DISPLAY "WITH AN ADDRESS"
           PERFORM TEST-P
           PERFORM MOVE-P
           STOP RUN.
       TEST-P.
           IF A-ON
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF"
           END-IF.
       MOVE-P.
           MOVE R TO W.
           DISPLAY "W=" W.

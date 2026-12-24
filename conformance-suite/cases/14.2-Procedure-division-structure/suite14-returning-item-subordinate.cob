      *>--- conformance-case
      *> id: suite14-returning-item-subordinate
      *> rules: [SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_returning_item_redefined_later
      *> source-format: fixed
      *>---
      *> §2014:14.2.2 SR5: "Data-name-2 shall be defined as a level 01
      *> entry or level 77 entry in the linkage section."
      *> §2014:14.2.2 SR5: "The data description entry for data-name-2
      *> shall not contain a BASED clause or a REDEFINES clause."
      *> The returning item is in the linkage section but subordinate to
      *> a level 01 entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBOON24.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "WBOON24N" AS NESTED RETURNING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBOON24N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 L PIC X(4).
<<     PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE "MNOP" TO L
           GOBACK.
       END PROGRAM WBOON24N.
       END PROGRAM WBOON24.

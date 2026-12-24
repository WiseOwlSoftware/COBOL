      *>--- conformance-case
      *> id: suite14-returning-item-based
      *> rules: [SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_returning_item_redefined_later
      *> source-format: fixed
      *>---
      *> §2014:14.2.2 SR5: "Data-name-2 shall be defined as a level 01
      *> entry or level 77 entry in the linkage section."
      *> §2014:14.2.2 SR5: "The data description entry for data-name-2
      *> shall not contain a BASED clause or a REDEFINES clause."
      *> The returning item is a level 01 linkage item described with
      *> the BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBF0OZS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "WBF0OZSN" AS NESTED RETURNING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBF0OZSN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4) BASED.
<<     PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE "MNOP" TO L
           GOBACK.
       END PROGRAM WBF0OZSN.
       END PROGRAM WBF0OZS.

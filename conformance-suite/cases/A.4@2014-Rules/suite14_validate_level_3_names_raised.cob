      *>--- conformance-case
      *> id: suite14_validate_level_3_names_raised
      *> rules: [2014-DOC-A.4.13-10, DOC-A.4.14-10]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:A.4.13 item 10: "EC-VALIDATE exception conditions in the
      *> RAISING phrase of the EXIT and GOBACK statements"
      *> The called program raises EC-VALIDATE-FORMAT, for which its own
      *> source unit has no declarative, and returns with
      *> EC-VALIDATE-CONTENT, which the declarative of the caller
      *> receives. Both are nonfatal level-3 names. The control of the
      *> cases that write the level-2 name.
       >>TURN EC-VALIDATE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1M83WKO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-VALIDATE.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "W1M83WKO2"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM W1M83WKO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1M83WKO2.
       PROCEDURE DIVISION.
       MAIN-P.
           RAISE EXCEPTION EC-VALIDATE-FORMAT
           GOBACK RAISING EXCEPTION EC-VALIDATE-CONTENT.
       END PROGRAM W1M83WKO2.

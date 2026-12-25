      *>--- conformance-case
      *> id: pb5577-validate-present-when
      *> rules: [2014-GR-14.9.46.3-4,
      *>    FMT-13.18.41.2, GR-13.18.41.1-2, GR-13.18.41.4-1,
      *>    GR-13.18.41.4-4, GR-13.18.41.4-5, GR-13.18.41.4-6,
      *>    GR-14.9.50.4-4, GR-14.9.50.4-7, GR-13.18.17.4-1,
      *>    2014-DOC-A.4.13-5, 2014-GR-13.18.44.3-3,
      *>    2014-GR-13.18.41.3-5, 2002-GR-13.16.39.3-5,
      *>    GR-13.18.44.4-3, 2002-GR-13.16.42.3-3, 2002-GR-14.8.46.3-4,
      *>    2002-GR-13.16.16.3-1, 2014-GR-13.18.17.3-1,
      *>    2002-GR-13.16.39.3-1, 2014-GR-13.18.41.3-1,
      *>    2002-GR-13.16.39.3-4, 2014-GR-13.18.41.3-4,
      *>    2002-GR-14.8.46.3-7, 2014-GR-14.9.46.3-7, DOC-A.4.14-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.41 PRESENT WHEN, format 2 (§2002:13.16.39),
      *> in a VALIDATE statement (§2023:14.9.50). TRACE7 displays
      *> "CHECK" and its argument and returns 1, so an INVALID clause
      *> "TRACE7(x) = 0" is never true and records which relation
      *> checks ran (stage four); a PRESENT WHEN "TRACE7(x) = 1" is
      *> always true and records when condition-2 is evaluated.
      *>   - condition-2 is evaluated once, at format validation
      *>     (§2023:13.18.41.4 GR5): "PRESENT T" appears once per
      *>     occurrence, before every relation check;
      *>   - a false condition-2 leaves the subject and its
      *>     subordinates unprocessed at every stage (GR5 b): the
      *>     view the KIND does not select is never checked, so its
      *>     contents raise nothing and its INVALID clause never runs;
      *>   - a table element's condition-2 is evaluated for each
      *>     occurrence (§2023:14.9.50.4 GR7 b: "each occurrence of the
      *>     data item to be processed independently"): two "PRESENT"
      *>     lines, and with U-ON "N" no occurrence of U is checked;
      *>   - REDEFINES and PRESENT WHEN select one format of one
      *>     storage (§2002:13.16.42.3 GR3);
      *>   - condition-2 reads the default value of KIND when KIND is
      *>     invalid on format (§2023:13.18.17.4 GR1; KIND DEFAULT 1),
      *>     as Annex D.22.8.2's IN-TYPE does: run 4 selects BODY-1.
      *>   - GR6 (condition-2 names no later DESTINATION operand)
      *>     holds here: nothing a condition-2 reads is a
      *>     DESTINATION, and condition-2 is evaluated before the
      *>     distribution stage moves anything.
      *> Run 1: BODY-1 valid. Run 2: BODY-2 valid, U absent.
      *> Run 3: NUM out of its VALID range, EC-VALIDATE-CONTENT.
      *> Run 4: KIND invalid on format, BODY-1 selected by its
      *> default, NAME invalid on format: EC-VALIDATE-FORMAT, and
      *> NAME is not checked on relation (GR5).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE7.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X(7).
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "  " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  KIND      PIC 9 DEFAULT 1.
           05  BODY-1    PRESENT WHEN KIND = 1.
               10  NAME  PIC A(3)
                         INVALID WHEN FUNCTION TRACE7("CHECK N") = 0.
           05  BODY-2    REDEFINES BODY-1 PRESENT WHEN KIND = 2.
               10  NUM   PIC 9(3).
                   88    VALUES 100 THRU 199 VALID.
           05  U         PIC X OCCURS 2
                         PRESENT WHEN U-ON = "Y"
                           AND FUNCTION TRACE7("PRESENT") = 1
                         INVALID WHEN FUNCTION TRACE7("CHECK U") = 0.
       01  REC-X REDEFINES REC PIC X(6).
       01  U-ON          PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 kind 1"
           MOVE "1ABCxy" TO REC-X
           MOVE "Y" TO U-ON
           VALIDATE REC
           DISPLAY "2 kind 2"
           MOVE "2150--" TO REC-X
           MOVE "N" TO U-ON
           VALIDATE REC
           DISPLAY "3 kind 2 out of range"
           MOVE "2250x-" TO REC-X
           MOVE "Y" TO U-ON
           VALIDATE REC
           DISPLAY "4 kind defaulted"
           MOVE "A123xy" TO REC-X
           VALIDATE REC
           STOP RUN.
       END PROGRAM PB5577P.

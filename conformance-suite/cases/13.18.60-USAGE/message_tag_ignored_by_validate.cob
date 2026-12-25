      *>--- conformance-case
      *> id: message_tag_ignored_by_validate
      *> rules: [GR-13.18.60.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR3: "A data item with usage index,
      *> message-tag, object reference, pointer, function-pointer, or
      *> program-pointer is ignored by the VALIDATE statement."
      *> The group G has a number that is valid and a message tag that no
      *> statement has given a value. The tag is ignored, so no exception
      *> condition of EC-VALIDATE exists and the status of A is "no
      *> error".
      *> Fails if the VALIDATE statement is refused for the group, or
      *> finds the tag invalid.
       >>TURN EC-VALIDATE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALMSGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TG TYPEDEF STRONG.
           05  A   PIC 9(2).
           05  MT  USAGE MESSAGE-TAG.
       01  G TYPE TG.
       01  ST.
           05  S1 PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR A OF G
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR A OF G.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       D-P.
           DISPLAY "WRONG: AN ITEM IS INVALID".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 12 TO A OF G
           MOVE "?" TO S1
           VALIDATE G
           DISPLAY "VALID " S1
           STOP RUN.

      *>--- conformance-case
      *> id: dynamic_length_item_disagrees_with_clause
      *> rules: [GR-14.6.13.2-5]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.5, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.2 5): "When the internal format of a
      *> dynamic-length elementary item is not correctly formed or does
      *> not agree with the corresponding DYNAMIC LENGTH clause an
      *> EC-DATA-INCOMPATIBLE exception condition is set to exist."
      *> DYNLSUB describes with LIMIT 4 what the main program describes
      *> with LIMIT 10: the parameter F, which occupies the storage of
      *> the argument D, and the item EX of an external record. When
      *> the main program has stored 8 characters, the content does not
      *> agree with LIMIT 4: the MOVE that sends the item raises the
      *> condition, the declarative runs and RESUME goes on after the
      *> MOVE, so W4 keeps its periods. When it has stored 2
      *> characters, the content agrees and the MOVE is executed.
      *> Fails if the disagreement is not detected (W4 then shows
      *> ABCD), or if the condition is raised for content that agrees.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D        PIC X DYNAMIC LENGTH LIMIT 10.
       01  DYNLREC  EXTERNAL.
           05  EH   PIC X(2).
           05  EX   PIC X DYNAMIC LENGTH LIMIT 10.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCDEFGH" TO D
           MOVE "AB" TO EX
           DISPLAY "PARAMETER 8, EXTERNAL 2"
           CALL "DYNLSUB" USING D
           MOVE "AB" TO D
           MOVE "ABCDEFGH" TO EX
           DISPLAY "PARAMETER 2, EXTERNAL 8"
           CALL "DYNLSUB" USING D
           DISPLAY "END"
           STOP RUN.
       END PROGRAM DYNLMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W4       PIC X(4).
       01  DYNLREC  EXTERNAL.
           05  EH   PIC X(2).
           05  EX   PIC X DYNAMIC LENGTH LIMIT 4.
       LINKAGE SECTION.
       01  F        PIC X DYNAMIC LENGTH LIMIT 4.
       PROCEDURE DIVISION USING F.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D1-P.
           DISPLAY "EC-DATA-INCOMPATIBLE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "...." TO W4
           MOVE F TO W4
           DISPLAY "PARAMETER [" W4 "]"
           MOVE "...." TO W4
           MOVE EX TO W4
           DISPLAY "EXTERNAL  [" W4 "]"
           GOBACK.
       END PROGRAM DYNLSUB.

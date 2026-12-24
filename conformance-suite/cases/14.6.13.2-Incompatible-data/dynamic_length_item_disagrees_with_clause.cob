      *>--- conformance-case
      *> id: dynamic_length_item_disagrees_with_clause
      *> rules: [GR-14.6.13.2-5, 2014-GR-14.6.12.2-5]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.5, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.2 5): "When the internal format of a
      *> dynamic-length elementary item is not correctly formed or does
      *> not agree with the corresponding DYNAMIC LENGTH clause an
      *> EC-DATA-INCOMPATIBLE exception condition is set to exist." The
      *> method describes with LIMIT 4 the item that the program
      *> describes with LIMIT 10. The program passes the group by
      *> reference with INVOKE, which is legal: the groups are
      *> compatible (14.8.2.2), because "Two dynamic-length elementary
      *> items always match, regardless of their definitions"
      *> (8.5.1.12.3). With 8 characters the content does not agree
      *> with LIMIT 4: the MOVE that sends the item raises the
      *> condition, the declarative runs and RESUME goes on after the
      *> MOVE, so W keeps its periods. With 2 characters the content
      *> agrees and the MOVE is executed. The 2014 edition has the same
      *> rules (§2014:14.6.12.2 5), §2014:8.5.1.9.3).
      *> Fails if the disagreement is not detected (W then shows ABCD),
      *> or if the condition is raised for content that agrees.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. DYNLCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  W        PIC X(4).
       LINKAGE SECTION.
       01  G.
           05  LH   PIC X(2).
           05  LX   PIC X DYNAMIC LENGTH LIMIT 4.
       PROCEDURE DIVISION USING G.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D1-P.
           DISPLAY "EC-DATA-INCOMPATIBLE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "...." TO W
           MOVE LX TO W
           DISPLAY "SENT [" W "]"
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS DYNLCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DYNLCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O        USAGE OBJECT REFERENCE DYNLCLS.
       01  G.
           05  LH   PIC X(2).
           05  LX   PIC X DYNAMIC LENGTH LIMIT 10.
       PROCEDURE DIVISION.
       P1.
           INVOKE DYNLCLS "NEW" RETURNING O
           MOVE "ABCDEFGH" TO LX
           DISPLAY "8 CHARACTERS"
           INVOKE O "SHOW" USING G
           MOVE "AB" TO LX
           DISPLAY "2 CHARACTERS"
           INVOKE O "SHOW" USING G
           DISPLAY "END"
           STOP RUN.
       END PROGRAM DYNLMAIN.

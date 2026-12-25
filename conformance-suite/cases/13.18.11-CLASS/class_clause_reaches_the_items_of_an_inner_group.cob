      *>--- conformance-case
      *> id: class_clause_reaches_the_items_of_an_inner_group
      *> rules: [GR-13.18.11.4-4, 2014-GR-13.18.11.3-4,
      *>    2002-GR-13.16.11.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.11.3 GR4 (§2023:13.18.11.4 GR4, §2002:13.16.11.3
      *> GR4): "If the subject of the entry is an alphanumeric group
      *> item or national group item, general rules 2 and 3 are applied
      *> to each of its subordinate elementary items". G has the CLASS
      *> clause; B is an elementary item of H, a group inside G.
      *> 1: every character of G is a digit, nothing is raised. 2: B
      *> holds a letter, which raises EC-VALIDATE-CONTENT.
      *> Fails if the CLASS clause reaches only the entries directly
      *> below G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 G CLASS IS NUMERIC.
             10 A PIC X.
             10 H.
                15 B PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  CONTENT".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
       >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1".
           MOVE "123" TO G.
           VALIDATE G.
           DISPLAY "2".
           MOVE "12X" TO G.
           VALIDATE G.
           DISPLAY "END".
           STOP RUN.

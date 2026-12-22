      *>--- conformance-case
      *> id: method_word_hides_the_qualified_object_item
      *> rules: [GR-11.7.4-5, 2014-GR-11.7.3-5, 2002-GR-11.6.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2023 11.7.4 GR5 (2014 11.7.3 GR5, 2002 11.6.3 GR5): the
      *> object's X, a word the method declares too, "is inaccessible
      *> to this method", so X OF OG, which only the object's
      *> declaration could satisfy, identifies nothing there. Refused
      *> at every edition with the paragraph. Control:
      *> method_word_leaves_the_other_object_items.
       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OG.
          05 X PIC X(3) VALUE "OBJ".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X PIC X(3) VALUE "MTH".
       PROCEDURE DIVISION.
           DISPLAY X OF OG.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CB.
       PROCEDURE DIVISION.
           INVOKE CB "NEW" RETURNING O.
           INVOKE O "SHOWIT".
           STOP RUN.
       END PROGRAM R18M.

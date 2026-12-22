      *>--- conformance-case
      *> id: method_word_leaves_the_other_object_items
      *> rules: [GR-11.7.4-5, 2014-GR-11.7.3-5, 2002-GR-11.6.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2023 11.7.4 GR5 (2014 11.7.3 GR5, 2002 11.6.3 GR5): the
      *> control of method_word_hides_the_qualified_object_item. The
      *> method declares Y and not X, so the object's X OF OG is
      *> accessible.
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
       01 Y PIC X(3) VALUE "MTH".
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

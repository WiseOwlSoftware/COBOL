      *>--- conformance-case
      *> id: 2014-GR-11_7_3-5
      *> rules: [2014-GR-11.7.3-5, GR-11.7.4-5, 2002-GR-11.6.3-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a reference to a
      *>    name that is not declared where it is used stands in the
      *>    source text"}
      *> control: 2014-GR-11_7_3-5-control
      *> source-format: fixed
      *>---
      *> §2014:11.7.3 GR5 (§2023:11.7.4 GR5, §2002:11.6.3 GR5): "If a
      *> given user-defined word is defined in the data division of this
      *> method definition and in the data division of the containing
      *> object definition, the use of that word in this method refers
      *> to the declaration in this method. The declaration in the
      *> containing object definition is inaccessible to this method."
      *> X is an item of the method and an item of the group OG of the
      *> object definition. X OF OG names the second, which the method
      *> cannot reach, and the X of the method is not in OG.
      *> Fails if the qualification reaches the hidden item.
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
<<         DISPLAY X OF OG.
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

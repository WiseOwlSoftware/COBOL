      *>--- conformance-case
      *> id: function-address-in-a-data-pointer
      *> rules: [GR-8.4.3.12.4-1, 2014-GR-8.4.2.12.3-1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the syntax
      *>    rule of the SET statement on its sending pointer refuses
      *>    the category that this general rule gives the item"}
      *> control: function-address-in-a-data-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.4 GR1 (§2014:8.4.2.12.3 GR1): the identifier
      *> "creates a unique data item of class pointer and category
      *> function-pointer". What a data-pointer is set to "shall be of
      *> category data-pointer" (§2023:14.9.39.3 SR17, §2014:14.9.35.2
      *> SR17).
      *> Fails if a compiler gives the item the class pointer and no
      *> category.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R.
           GOBACK.
       END FUNCTION FADDRFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRDP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP USAGE POINTER.
       01 FP USAGE FUNCTION-POINTER TO FADDRFN.
       PROCEDURE DIVISION.
       MAIN-P.
           SET DP TO NULL.
           SET FP TO NULL.
<<         SET DP TO ADDRESS OF FUNCTION FADDRFN.
           IF FP NOT = NULL DISPLAY "SET" END-IF.
           STOP RUN.
       END PROGRAM FADDRDP.

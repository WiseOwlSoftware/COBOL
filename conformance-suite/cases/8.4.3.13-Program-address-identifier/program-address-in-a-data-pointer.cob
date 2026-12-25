      *>--- conformance-case
      *> id: program-address-in-a-data-pointer
      *> rules: [GR-8.4.3.13.4-1, 2014-GR-8.4.2.13.3-1,
      *>    2002-GR-8.4.2.12.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the syntax
      *>    rule of the SET statement on its sending pointer refuses
      *>    the category that this general rule gives the item"}
      *> control: program-address-in-a-data-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.4 GR1 (§2014:8.4.2.13.3 GR1, §2002:8.4.2.12.3
      *> GR1): the identifier "creates a unique data item of class
      *> pointer and category program-pointer". What a data-pointer is
      *> set to "shall be of category data-pointer" (§2023:14.9.39.3
      *> SR17, §2014:14.9.35.2 SR17, §2002:14.8.35.2 SR17).
      *> Fails if a compiler gives the item the class pointer and no
      *> category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDRDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET DP TO NULL.
           SET PP TO NULL.
<<         SET DP TO ADDRESS OF PROGRAM "PADDRSB".
           IF PP NOT = NULL DISPLAY "SET" END-IF.
           STOP RUN.
       END PROGRAM PADDRDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDRSB.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PADDRSB.

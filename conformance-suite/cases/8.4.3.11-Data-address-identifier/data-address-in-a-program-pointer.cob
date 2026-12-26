      *>--- conformance-case
      *> id: data-address-in-a-program-pointer
      *> rules: [GR-8.4.3.11.4-1, 2014-GR-8.4.2.11.3-1,
      *>    2002-GR-8.4.2.11.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the syntax
      *>    rule of the SET statement on its sending pointer refuses
      *>    the category that this general rule gives the item"}
      *> control: data-address-in-a-program-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.4 GR1 (§2014:8.4.2.11.3 GR1, §2002:8.4.2.11.3
      *> GR1): the identifier "creates a unique data item of class
      *> pointer and category data-pointer". What a program-pointer is
      *> set to "shall be of category program-pointer"
      *> (§2023:14.9.39.3 SR21, §2014:14.9.35.2 SR21, §2002:14.8.35.2
      *> SR20).
      *> Fails if a compiler gives the item the class pointer and no
      *> category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DADDRPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           SET DP TO NULL.
           SET PP TO NULL.
<<         SET PP TO ADDRESS OF X.
           IF DP NOT = NULL DISPLAY "SET" END-IF.
           STOP RUN.

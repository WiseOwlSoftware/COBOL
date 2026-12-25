      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-27-2
      *> rules: [SR-14.9.39.3-27, 2014-SR-14.9.35.2-27,
      *>    2002-SR-14.8.35.2-26]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_35_2-27-2-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR27 (§2014:14.9.35.2 SR27, §2002:14.8.35.2
      *> SR26): "Identifier-10 shall reference an elementary data item
      *> of category data-pointer." PP of the marked statement is of
      *> class pointer too, but of category program-pointer. Fails if
      *> only the class is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR27PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 DP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO NULL
           SET DP TO LOCALE LC_ALL
<<         SET LOCALE LC_ALL TO PP
           DISPLAY "DONE"
           STOP RUN.

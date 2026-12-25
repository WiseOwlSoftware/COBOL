      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-28-2
      *> rules: [2014-SR-14.9.35.2-28, 2002-SR-14.8.35.2-27,
      *>    SR-14.9.39.3-28]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_35_2-28-2-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.2 SR28 (§2002:14.8.35.2 SR27, §2023:14.9.39.3
      *> SR28): "Identifier-11 shall reference an elementary data item of
      *> category data-pointer." PP is of class pointer too, but of
      *> category program-pointer.
      *> Fails if only the class is tested.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR28PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 DP USAGE POINTER.
       PROCEDURE DIVISION.
           SET PP TO NULL
           SET DP TO NULL
<<         SET PP TO LOCALE LC_ALL
           IF DP NOT = NULL AND PP = NULL
               DISPLAY "LOCALE SAVED"
           END-IF
           STOP RUN.

      *>--- conformance-case
      *> id: value-alphanumeric-for-national-edited-flagged
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value_national_for_national_edited
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR5: "If the item is of category national or
      *> national-edited, literals in the VALUE clause shall be national
      *> literals." (§2014:13.18.63.2 SR5 and §2002:13.16.61.2 SR5: an
      *> item of class national, which a national-edited item is.) E is
      *> national-edited and its literal is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VNEDA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E PIC NN/NN VALUE "AB/CD".
       PROCEDURE DIVISION.
       MAIN-P.
           IF E = N"AB/CD" DISPLAY "OK" END-IF
           STOP RUN.

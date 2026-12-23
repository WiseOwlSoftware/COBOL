      *>--- conformance-case
      *> id: pb7992-validate-varying-named-like-a-constant
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64.3 SR2 (§2002:13.16.62.2 SR2, §2014:13.18.64.2
      *> SR2): "Data-name-1 shall not be defined elsewhere in the source
      *> element". §2023:8.3.2.2 lets a constant-name and a data-name be one
      *> word, but the constant entry defines the word, so this rule
      *> refuses data-name-1: COBOL9097.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KON CONSTANT AS 5.
       01  REC.
           05  ROW OCCURS 2 VARYING KON.
               10  S PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           STOP RUN.

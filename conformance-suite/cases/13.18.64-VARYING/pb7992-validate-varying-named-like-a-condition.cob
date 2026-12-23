      *>--- conformance-case
      *> id: pb7992-validate-varying-named-like-a-condition
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64.3 SR2 (§2002:13.16.62.2 SR2, §2014:13.18.64.2
      *> SR2): "Data-name-1 shall not be defined elsewhere in the source
      *> element". §2023:8.3.2.2 (§2002:8.3.1.1.1, §2014:8.3.1.1.1): "Within
      *> a source element, a given user-defined word may be used as only
      *> one type of user-defined word". 
      *> CND is a condition-name and data-name-1 of a data description
      *> entry's VARYING clause: COBOL2692.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7992D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9.
           88 CND VALUE 1.
       01  REC.
           05  ROW OCCURS 2 VARYING CND.
               10  S PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           STOP RUN.

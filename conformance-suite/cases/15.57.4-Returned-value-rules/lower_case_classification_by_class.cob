*>--- conformance-case
*> id: lower_case_classification_by_class
*> rules: [RV-15.57.4-3, GR-12.3.6.4-5]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.57.4 RV3: without locale-name-1 and with a locale in effect for character classification, "the correspondence of
      *> uppercase to lowercase letters is determined from locale category LC_CTYPE". §2023:12.3.6.4 GR5j: without
      *> locale-phrase-2 the national classification is that of the coded character set. OBJECT-COMPUTER names Turkish for
      *> alphanumeric only: "I" is U+0131 there (ORD 306) and N"I" is N"i" (ORD 106). The contained program inherits it (GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LWCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD(FUNCTION LOWER-CASE("I")) TO E
           DISPLAY "X=" E
           MOVE FUNCTION ORD(FUNCTION LOWER-CASE(N"I")) TO E
           DISPLAY "N=" E
           CALL "LWIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LWIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD(FUNCTION LOWER-CASE("I")) TO E
           DISPLAY "X=" E
           MOVE FUNCTION ORD(FUNCTION LOWER-CASE(N"I")) TO E
           DISPLAY "N=" E
           GOBACK.
       END PROGRAM LWIN.
       END PROGRAM LWCLS.

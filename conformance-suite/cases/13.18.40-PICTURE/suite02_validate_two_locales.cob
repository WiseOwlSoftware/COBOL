      *>--- conformance-case
      *> id: suite02_validate_two_locales
      *> rules: [GR-13.18.40.4-19, 2014-GR-13.18.40.3-18,
      *>    2002-GR-13.16.38.3-18]
      *> accept: {from: 2002}
      *> requires: [A.4.9, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR19 (§2014:13.18.40.3 GR18,
      *> §2002:13.16.38.3 GR18): "The validation is carried out in
      *> accordance with the character classification and monetary
      *> specification in the locale." The separators of the two
      *> locales differ. The image each item gets from a MOVE is
      *> valid in that item, and the image of the item of the other
      *> locale is not.
      *> A compiler that validates with one locale, or without a
      *> locale, gives both contents of an item the same result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02VTL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  A PIC Z(6)9.99 LOCALE IS L1 SIZE IS 20.
       01  R2.
           05  B PIC Z(6)9.99 LOCALE IS L2 SIZE IS 20.
       01  R3.
           05  C PIC Z(6)9.99 LOCALE IS L2 SIZE IS 20.
       01  ST.
           05  S-A PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR A
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR A.
           05  S-B PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR B
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR B.
           05  S-C PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR C
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
               FOR C.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234567.89 TO A B
           MOVE R1 TO R3
           IF R1 NOT = R2 DISPLAY "THE IMAGES DIFFER" END-IF
           MOVE ALL "?" TO ST
           VALIDATE R1 R2 R3
           DISPLAY "OWN " S-A S-B " OTHER " S-C
           STOP RUN.

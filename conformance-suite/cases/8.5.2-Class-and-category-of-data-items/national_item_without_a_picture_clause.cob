      *>--- conformance-case
      *> id: national_item_without_a_picture_clause
      *> rules: [GR-8.5.2.10-2, 2014-GR-8.5.2.8-2, 2002-GR-8.5.2.7-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.10 item 2 (§2014:8.5.2.8, §2002:8.5.2.7): of
      *> category national is "An elementary data item described with a
      *> VALUE clause containing a national literal and described
      *> without a PICTURE clause."
      *> W is of class national, so it may be the argument of
      *> DISPLAY-OF, and of category national, so INITIALIZE changes it
      *> with REPLACING NATIONAL and leaves it alone with REPLACING
      *> ALPHANUMERIC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATNOPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION DISPLAY-OF (W) = "ABC"
               DISPLAY "CLASS NATIONAL"
           ELSE
               DISPLAY "?"
           END-IF
           INITIALIZE W REPLACING NATIONAL DATA BY N"XYZ"
           IF W = N"XYZ"
               DISPLAY "CATEGORY NATIONAL"
           ELSE
               DISPLAY "?"
           END-IF
           INITIALIZE W REPLACING ALPHANUMERIC DATA BY "QRS"
           IF W = N"XYZ"
               DISPLAY "NOT ALPHANUMERIC"
           ELSE
               DISPLAY "?"
           END-IF
           STOP RUN.

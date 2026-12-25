      *>--- conformance-case
      *> id: edited_item_in_reference_modification
      *> rules: [1985-GR-IV.4.3.8.4.4-2]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.4.4 GR2: a data item described as "alphanumeric
      *> edited" is "operated upon for purposes of reference
      *> modification as if it were redefined as an alphanumeric data
      *> item of the same size".
      *> AE is PIC XX/XX and holds 12/CD. Its first two characters are
      *> moved to a numeric item as alphanumeric ones: 12, and one more
      *> is 13. PQRST moved to its five characters is not edited, so the
      *> third is R and not a slant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XX/XX.
       01 N PIC 99.
       01 N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "12CD" TO AE.
           DISPLAY AE.
           MOVE AE (1:2) TO N.
           ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY N-E.
           MOVE "PQRST" TO AE (1:5).
           DISPLAY AE.
           STOP RUN.

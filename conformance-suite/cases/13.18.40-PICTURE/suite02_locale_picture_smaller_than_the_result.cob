      *>--- conformance-case
      *> id: suite02_locale_picture_smaller_than_the_result
      *> rules: [GR-13.18.40.5-14, 2014-GR-13.18.40.4-14,
      *>    2002-GR-13.16.38.4-14]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 rule 14b (§2014:13.18.40.4,
      *> §2002:13.16.38.4): if the item is smaller than the
      *> hypothetical item, "the leftmost character positions of
      *> the hypothetical data item are truncated". The
      *> hypothetical item of Z(4)9 holds four suppressed zeros and
      *> 5, and the item has one position. Only spaces of suppressed
      *> zeros are truncated, so EC-LOCALE-SIZE is not raised. The
      *> value has one digit, for the size of a group is the locale's.
      *> A compiler that truncates on the right prints [ ].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02LPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z(4)9 LOCALE SIZE IS 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E
           DISPLAY "[" E "]"
           STOP RUN.

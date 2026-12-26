      *>--- conformance-case
      *> id: week_date_year_edges
      *> rules: [GR-15.3.1.7-p2, 2014-GR-15.3.1.1.6-p2,
      *>    2014-GR-15.3.1.1.6-p4, GR-15.3.1.7-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.1.7 p2 (GR-15.3.1.7-p2): "The
      *> first week of a given year is the week that includes January 4
      *> of that year. The last week of a given year is the week
      *> immediately preceding the first week of the following year."
      *> Dates at year edges fall in the last week of one year or week 1
      *> of the next, as the week numbering requires.
      *> The days of January before week 1 are in the last week of the
      *> year before, which is not always week 53. January 4 is a Monday
      *> in 2021, a Tuesday in 2022 and a Wednesday in 2023, so week 1
      *> begins on 2021-01-04, 2022-01-03 and 2023-01-02, each time 52
      *> weeks after the one before. So 2022-01-01, a Saturday, is
      *> 2021-W52-6 and 2023-01-01, a Sunday, is 2022-W52-7. Fails if a
      *> date before week 1 is always given week 53.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFTWK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D"
               FUNCTION INTEGER-OF-DATE(20201231)) TO S
           DISPLAY "D20201231=" S(1:10)
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D"
               FUNCTION INTEGER-OF-DATE(20210103)) TO S
           DISPLAY "D20210103=" S(1:10)
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D"
               FUNCTION INTEGER-OF-DATE(20210104)) TO S
           DISPLAY "D20210104=" S(1:10)
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D"
               FUNCTION INTEGER-OF-DATE(20181231)) TO S
           DISPLAY "D20181231=" S(1:10)
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D"
               FUNCTION INTEGER-OF-DATE(20160103)) TO S
           DISPLAY "D20160103=" S(1:10)
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D"
               FUNCTION INTEGER-OF-DATE(20220101)) TO S
           DISPLAY "D20220101=" S(1:10)
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D"
               FUNCTION INTEGER-OF-DATE(20230101)) TO S
           DISPLAY "D20230101=" S(1:10)
           STOP RUN.

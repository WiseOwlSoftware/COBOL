      *>--- conformance-case
      *> id: suite14_combined_format_pairs
      *> rules: [2014-GR-15.3.1.3-p3, GR-15.3.3.7-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.3 p3: "Combinations of basic date formats with
      *> extended time formats, or of extended date formats with basic
      *> time formats, are not allowed."
      *> The pairs the rule leaves: a basic date with a basic time,
      *> twice, and an extended date with an extended time, twice.
      *> Integer date 100000 is 1874-10-16, day 289 of the year, Friday
      *> of week 42. A compiler that refuses one of these pairs, or
      *> writes one part in the other form, fails; the two mixed pairs
      *> are refused by pb11-format-kind-chimera and
      *> suite14-combined-format-basic-date-extended-time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W8ZDZUF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(24).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" 100000 3600) TO T
           DISPLAY "[" T "]"
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYDDDThhmmssZ" 100000 3600) TO T
           DISPLAY "[" T "]"
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYY-MM-DDThh:mm:ss" 100000 3600) TO T
           DISPLAY "[" T "]"
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYY-Www-DThh:mm:ss.s" 100000 3600) TO T
           DISPLAY "[" T "]"
           STOP RUN.

      *>--- conformance-case
      *> id: suite23_flag_14_numeric_edited_zero
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 g): "NUM-ED-ZERO-FIG-CONSTANT. The use of
      *> the figurative constant ZERO in the VALUE clause for a
      *> numeric-edited data item shall be flagged."
      *> The format (§2023:7.3.15.2) spells the option
      *> NUM-ED-ZERO-FIGCONST.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 NUM-ED-ZERO-FIGCONST ON
       01 E PIC ZZ9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" E "]"
           STOP RUN.

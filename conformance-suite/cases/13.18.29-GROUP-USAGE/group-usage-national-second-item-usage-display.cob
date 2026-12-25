      *>--- conformance-case
      *> id: group-usage-national-second-item-usage-display
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group_usage_national_over_two_national_items
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR3 (§2014:13.18.29.2 SR3, §2002:13.16.27.2
      *> SR3): "All elementary items subordinate to the subject of the
      *> entry shall be explicitly or implicitly described as usage
      *> national."
      *> The first item, A, is of usage national. The second, B, has
      *> usage display. A compiler that checks only the first item of
      *> the group accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNAT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           05  A PIC N(2).
<<         05  B PIC 9(2) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.

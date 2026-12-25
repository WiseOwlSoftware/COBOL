      *>--- conformance-case
      *> id: c13n2-value-thru-at-non-88
      *> rules: [1985-GR-VI.5.15.5-2, SR-13.18.63.3-33,
      *>    2014-SR-13.18.63.2-28, 2002-SR-13.16.61.2-25,
      *>    1985-SR-IV.2.1.3-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "a THRU phrase at a level other than 88, or its two literals, are written in the entry"}
      *> control: c13n2-value-thru-at-non-88-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3: "Formats 3 and 5 may be specified only when the
      *> level-number of the subject of the entry is 88." (§1985:VI.5.15.5
      *> GR2: "Format 2 can be used only in connection with
      *> condition-names".)
      *> A VALUE clause with a THRU phrase is written at level 01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C289920E3C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W PIC 9 VALUE 1 THRU 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.

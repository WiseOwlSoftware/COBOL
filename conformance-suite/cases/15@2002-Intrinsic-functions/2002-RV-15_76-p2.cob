      *>--- conformance-case
      *> id: 2002-RV-15_76-p2
      *> rules: [2002-RV-15.73-p2, 2014-RV-15.83-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of TEST-DATE-YYYYMMDD (§2002:15.73 p2): it stands
      *> in a subscript, whose value shall be an integer. The month 13
      *> is in error, so the value is 2 and the element the third.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSTINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(5) OCCURS 4 TIMES.
       PROCEDURE DIVISION.
           MOVE "VALID" TO E (1)
           MOVE "YEAR" TO E (2)
           MOVE "MONTH" TO E (3)
           MOVE "DAY" TO E (4)
           DISPLAY E (FUNCTION TEST-DATE-YYYYMMDD (20021301) + 1)
           STOP RUN.

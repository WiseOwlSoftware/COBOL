      *>--- conformance-case
      *> id: 2014-GR-7_3_15_3-2-2
      *> rules: [2014-GR-7.3.15.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> environment: {WISEOWL_COBOL_CLOCK: "2016-12-31T23:59:59.9999999+00:00"}
      *> portable: unverified
      *>---
      *> §2014:7.3.15.3 GR2: "the implementor defines whether a value
      *> greater than 59 may be reported". ON is implied by the directive
      *> with no phrase (§2014:7.3.15.2).
      *> WiseOwl COBOL's determination (§2014:A.1 item 102): none is.
      *> The clock stands at the last tick before the leap second that
      *> ended 2016, so ACCEPT FROM TIME gives 23595999, and the seconds
      *> of CURRENT-DATE and of FORMATTED-CURRENT-DATE are 59. A clock
      *> that rounded the tick up or reported the leap second would
      *> print 60.
       >>LEAP-SECOND
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSEC2B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TM  PIC X(8).
       01 CDT PIC X(21).
       01 FCD PIC X(15).
       PROCEDURE DIVISION.
           ACCEPT TM FROM TIME
           DISPLAY TM
           MOVE FUNCTION CURRENT-DATE TO CDT
           DISPLAY CDT(13:2)
           MOVE FUNCTION FORMATTED-CURRENT-DATE(
               "YYYYMMDDThhmmss") TO FCD
           DISPLAY FCD(14:2)
           STOP RUN.

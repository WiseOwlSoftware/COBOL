      *>--- conformance-case
      *> id: suite23_leap_second_on_reports_59
      *> rules: [GR-7.3.17.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> environment: {WISEOWL_COBOL_CLOCK: "2016-12-31T23:59:59.9999999+00:00"}
      *> portable: unverified
      *>---
      *> §2023:7.3.17.4 GR2: "the implementor defines whether a value
      *> greater than 59 may be reported". ON is specified.
      *> WiseOwl COBOL's determination (DOC-A.1-111): none is.
      *> The clock stands at the last tick before the leap second that
      *> ended 2016, so ACCEPT FROM TIME gives 23595999, and the
      *> seconds of CURRENT-DATE and FORMATTED-CURRENT-DATE are 59.
      *> Fails if the tick is rounded up or the leap second reported:
      *> the seconds are then 60.
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSECON.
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

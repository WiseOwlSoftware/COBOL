      *>--- conformance-case
      *> id: AR-15_40_3-5
      *> rules: [AR-15.40.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.40.3 AR5 (FORMATTED-DATETIME function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * FORMATTED-DATETIME WITH A UTC OFFSET (ARGUMENT-4)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTOFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DAY     PIC 9(9).
       01  WS-SECS    PIC 9(5) VALUE 3600.
       01  WS-OFF1    PIC S9(4) VALUE +330.
       01  WS-OFF2    PIC S9(4) VALUE -1439.
       01  WS-OFF3    PIC S9(4) VALUE +1439.
       PROCEDURE DIVISION.
           COMPUTE WS-DAY = FUNCTION INTEGER-OF-DATE(20000101)
           DISPLAY FUNCTION FORMATTED-DATETIME
               ("YYYY-MM-DDThh:mm:ss+hh:mm" WS-DAY WS-SECS WS-OFF1)
           DISPLAY FUNCTION FORMATTED-DATETIME
               ("YYYY-MM-DDThh:mm:ss+hh:mm" WS-DAY WS-SECS WS-OFF2)
           DISPLAY FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThhmmss+hhmm" WS-DAY WS-SECS WS-OFF3)
           STOP RUN.

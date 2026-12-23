      *>--- conformance-case
      *> id: 2014-GR-15_3_1_1_2-p3
      *> rules: [2014-GR-15.3.1.1.2-p3, 2014-GR-15.3.1.1.4-p1, 2014-GR-15.3.1.1.4-p2, 2014-GR-15.3.1.1.6-p1, 2014-GR-15.3.1.1.6-p3,
      *>    2014-RV-15.85.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.1.2 p3; §2014:15.3.1.1.4 p1; §2014:15.3.1.1.4 p2;
      *> §2014:15.3.1.1.6 p1; §2014:15.3.1.1.6 p3 (Date formats). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION.
       M.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "16001231")
           DISPLAY "cal 16001231 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "16010101")
           DISPLAY "cal 16010101 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "99991231")
           DISPLAY "cal 99991231 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240001")
           DISPLAY "cal 20240001 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20241301")
           DISPLAY "cal 20241301 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240100")
           DISPLAY "cal 20240100 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240132")
           DISPLAY "cal 20240132 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240229")
           DISPLAY "cal 20240229 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20230229")
           DISPLAY "cal 20230229 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "19000229")
           DISPLAY "cal 19000229 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20000229")
           DISPLAY "cal 20000229 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240431")
           DISPLAY "cal 20240431 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240430")
           DISPLAY "cal 20240430 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "15990316")
           DISPLAY "cal 15990316 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "00000101")
           DISPLAY "cal 00000101 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20241201")
           DISPLAY "cal 20241201 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "1601-01-01")
           DISPLAY "calx 1601-01-01 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-13-01")
           DISPLAY "calx 2024-13-01 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2023-02-29")
           DISPLAY "calx 2023-02-29 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024/01/01")
           DISPLAY "calx 2024/01/01 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-01/01")
           DISPLAY "calx 2024-01/01 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "1600-01-01")
           DISPLAY "calx 1600-01-01 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-02-29")
           DISPLAY "calx 2024-02-29 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-09-31")
           DISPLAY "calx 2024-09-31 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "1600001")
           DISPLAY "ord 1600001 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "1601001")
           DISPLAY "ord 1601001 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "9999365")
           DISPLAY "ord 9999365 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023000")
           DISPLAY "ord 2023000 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023001")
           DISPLAY "ord 2023001 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023365")
           DISPLAY "ord 2023365 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023366")
           DISPLAY "ord 2023366 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2024366")
           DISPLAY "ord 2024366 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2024367")
           DISPLAY "ord 2024367 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "1900366")
           DISPLAY "ord 1900366 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2000366")
           DISPLAY "ord 2000366 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023400")
           DISPLAY "ord 2023400 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2023-365")
           DISPLAY "ordx 2023-365 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2023-366")
           DISPLAY "ordx 2023-366 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2024-366")
           DISPLAY "ordx 2024-366 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2024/001")
           DISPLAY "ordx 2024/001 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "1600-001")
           DISPLAY "ordx 1600-001 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "1600W011")
           DISPLAY "wk 1600W011 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "1601W011")
           DISPLAY "wk 1601W011 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W001")
           DISPLAY "wk 2023W001 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W011")
           DISPLAY "wk 2023W011 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W521")
           DISPLAY "wk 2023W521 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W531")
           DISPLAY "wk 2023W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2026W531")
           DISPLAY "wk 2026W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2026W537")
           DISPLAY "wk 2026W537 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2020W531")
           DISPLAY "wk 2020W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2004W531")
           DISPLAY "wk 2004W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2032W531")
           DISPLAY "wk 2032W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W531")
           DISPLAY "wk 2024W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W528")
           DISPLAY "wk 2024W528 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W520")
           DISPLAY "wk 2024W520 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W540")
           DISPLAY "wk 2024W540 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023w011")
           DISPLAY "wk 2023w011 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023X011")
           DISPLAY "wk 2023X011 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2015W531")
           DISPLAY "wk 2015W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2016W531")
           DISPLAY "wk 2016W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2028W531")
           DISPLAY "wk 2028W531 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2026-W53-7")
           DISPLAY "wkx 2026-W53-7 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W53-1")
           DISPLAY "wkx 2023-W53-1 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W52-7")
           DISPLAY "wkx 2023-W52-7 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W52-0")
           DISPLAY "wkx 2023-W52-0 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W52-8")
           DISPLAY "wkx 2023-W52-8 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-w52-1")
           DISPLAY "wkx 2023-w52-1 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023W52-1")
           DISPLAY "wkx 2023W52-1 " R.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2020-W53-1")
           DISPLAY "wkx 2020-W53-1 " R.
           STOP RUN.

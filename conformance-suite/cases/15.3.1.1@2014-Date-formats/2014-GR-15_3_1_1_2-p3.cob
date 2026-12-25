      *>--- conformance-case
      *> id: 2014-GR-15_3_1_1_2-p3
      *> rules: [2014-GR-15.3.1.1.2-p3, 2014-GR-15.3.1.1.4-p1, 2014-GR-15.3.1.1.4-p2, 2014-GR-15.3.1.1.6-p1, 2014-GR-15.3.1.1.6-p3,
      *>    2014-RV-15.85.3-1, 2014-RV-15.6-T22.79, GR-15.3.1.7-p3, RV-15.92.4-1,
      *>    2014-GR-15.3.1.1.1-p2, GR-15.3.1.2-p2,
      *>    2014-GR-15.3.1.1.3-p2, GR-15.3.1.4-p2,
      *>    2014-GR-15.3.1.1.5-p2, GR-15.3.1.6-p2,
      *>    2014-GR-15.3.1.1.2-p2, GR-15.3.1.3-p2, GR-15.3.1.3-p3,
      *>    GR-15.3.1.5-p2, 2014-GR-15.3.1.1.2-p1, GR-15.3.1.3-p1,
      *>    2014-GR-15.3.1.1.6-p4, GR-15.3.1.7-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.1.2 p3; §2014:15.3.1.1.4 p1; §2014:15.3.1.1.4 p2;
      *> §2014:15.3.1.1.6 p1; §2014:15.3.1.1.6 p3 (Date formats). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2025 is a common year whose January 4 is a Saturday: it has 52
      *> weeks, so week 53 is in error at character 7. 53 weeks go with
      *> a Saturday in a leap year only (2020W531, 2032W531). Week 54 is
      *> in error in a year of 53 weeks too (2026W541).
      *> The second hyphen of YYYY-Www-D appears in the data like the
      *> first: 2023-W52x1 is in error at character 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 99.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       M.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "16001231")
           MOVE R TO R-E
           DISPLAY "cal 16001231 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "16010101")
           MOVE R TO R-E
           DISPLAY "cal 16010101 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "99991231")
           MOVE R TO R-E
           DISPLAY "cal 99991231 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240001")
           MOVE R TO R-E
           DISPLAY "cal 20240001 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20241301")
           MOVE R TO R-E
           DISPLAY "cal 20241301 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240100")
           MOVE R TO R-E
           DISPLAY "cal 20240100 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240132")
           MOVE R TO R-E
           DISPLAY "cal 20240132 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240229")
           MOVE R TO R-E
           DISPLAY "cal 20240229 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20230229")
           MOVE R TO R-E
           DISPLAY "cal 20230229 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "19000229")
           MOVE R TO R-E
           DISPLAY "cal 19000229 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20000229")
           MOVE R TO R-E
           DISPLAY "cal 20000229 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240431")
           MOVE R TO R-E
           DISPLAY "cal 20240431 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20240430")
           MOVE R TO R-E
           DISPLAY "cal 20240430 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "15990316")
           MOVE R TO R-E
           DISPLAY "cal 15990316 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "00000101")
           MOVE R TO R-E
           DISPLAY "cal 00000101 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD"
               "20241201")
           MOVE R TO R-E
           DISPLAY "cal 20241201 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "1601-01-01")
           MOVE R TO R-E
           DISPLAY "calx 1601-01-01 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-13-01")
           MOVE R TO R-E
           DISPLAY "calx 2024-13-01 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2023-02-29")
           MOVE R TO R-E
           DISPLAY "calx 2023-02-29 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024/01/01")
           MOVE R TO R-E
           DISPLAY "calx 2024/01/01 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-01/01")
           MOVE R TO R-E
           DISPLAY "calx 2024-01/01 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "1600-01-01")
           MOVE R TO R-E
           DISPLAY "calx 1600-01-01 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-02-29")
           MOVE R TO R-E
           DISPLAY "calx 2024-02-29 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DD"
               "2024-09-31")
           MOVE R TO R-E
           DISPLAY "calx 2024-09-31 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "1600001")
           MOVE R TO R-E
           DISPLAY "ord 1600001 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "1601001")
           MOVE R TO R-E
           DISPLAY "ord 1601001 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "9999365")
           MOVE R TO R-E
           DISPLAY "ord 9999365 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023000")
           MOVE R TO R-E
           DISPLAY "ord 2023000 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023001")
           MOVE R TO R-E
           DISPLAY "ord 2023001 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023365")
           MOVE R TO R-E
           DISPLAY "ord 2023365 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023366")
           MOVE R TO R-E
           DISPLAY "ord 2023366 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2024366")
           MOVE R TO R-E
           DISPLAY "ord 2024366 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2024367")
           MOVE R TO R-E
           DISPLAY "ord 2024367 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "1900366")
           MOVE R TO R-E
           DISPLAY "ord 1900366 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2000366")
           MOVE R TO R-E
           DISPLAY "ord 2000366 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYDDD"
               "2023400")
           MOVE R TO R-E
           DISPLAY "ord 2023400 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2023-365")
           MOVE R TO R-E
           DISPLAY "ordx 2023-365 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2023-366")
           MOVE R TO R-E
           DISPLAY "ordx 2023-366 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2024-366")
           MOVE R TO R-E
           DISPLAY "ordx 2024-366 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "2024/001")
           MOVE R TO R-E
           DISPLAY "ordx 2024/001 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-DDD"
               "1600-001")
           MOVE R TO R-E
           DISPLAY "ordx 1600-001 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "1600W011")
           MOVE R TO R-E
           DISPLAY "wk 1600W011 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "1601W011")
           MOVE R TO R-E
           DISPLAY "wk 1601W011 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W001")
           MOVE R TO R-E
           DISPLAY "wk 2023W001 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W011")
           MOVE R TO R-E
           DISPLAY "wk 2023W011 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W521")
           MOVE R TO R-E
           DISPLAY "wk 2023W521 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023W531")
           MOVE R TO R-E
           DISPLAY "wk 2023W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2026W531")
           MOVE R TO R-E
           DISPLAY "wk 2026W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2026W537")
           MOVE R TO R-E
           DISPLAY "wk 2026W537 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2026W541")
           MOVE R TO R-E
           DISPLAY "wk 2026W541 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2020W531")
           MOVE R TO R-E
           DISPLAY "wk 2020W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2004W531")
           MOVE R TO R-E
           DISPLAY "wk 2004W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2032W531")
           MOVE R TO R-E
           DISPLAY "wk 2032W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W531")
           MOVE R TO R-E
           DISPLAY "wk 2024W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W528")
           MOVE R TO R-E
           DISPLAY "wk 2024W528 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W520")
           MOVE R TO R-E
           DISPLAY "wk 2024W520 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2024W540")
           MOVE R TO R-E
           DISPLAY "wk 2024W540 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023w011")
           MOVE R TO R-E
           DISPLAY "wk 2023w011 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2023X011")
           MOVE R TO R-E
           DISPLAY "wk 2023X011 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2015W531")
           MOVE R TO R-E
           DISPLAY "wk 2015W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2016W531")
           MOVE R TO R-E
           DISPLAY "wk 2016W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2028W531")
           MOVE R TO R-E
           DISPLAY "wk 2028W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2025W531")
           MOVE R TO R-E
           DISPLAY "wk 2025W531 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD"
               "2025W527")
           MOVE R TO R-E
           DISPLAY "wk 2025W527 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2026-W53-7")
           MOVE R TO R-E
           DISPLAY "wkx 2026-W53-7 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W53-1")
           MOVE R TO R-E
           DISPLAY "wkx 2023-W53-1 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W52-7")
           MOVE R TO R-E
           DISPLAY "wkx 2023-W52-7 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W52-0")
           MOVE R TO R-E
           DISPLAY "wkx 2023-W52-0 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W52-8")
           MOVE R TO R-E
           DISPLAY "wkx 2023-W52-8 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-w52-1")
           MOVE R TO R-E
           DISPLAY "wkx 2023-w52-1 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023W52-1")
           MOVE R TO R-E
           DISPLAY "wkx 2023W52-1 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2023-W52x1")
           MOVE R TO R-E
           DISPLAY "wkx 2023-W52x1 " R-E.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYY-Www-D"
               "2020-W53-1")
           MOVE R TO R-E
           DISPLAY "wkx 2020-W53-1 " R-E.
           STOP RUN.

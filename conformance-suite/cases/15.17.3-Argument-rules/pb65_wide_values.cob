*>--- conformance-case
*> id: pb65_wide_values
*> rules: [AR-15.17.3-1, AR-15.17.3-2, RV-15.45.4-1, RV-15.79.4-1,
*>    RV-15.6-T21.39, RV-15.17.1-p2, RV-15.6-T21.73,
*>    2014-RV-15.6-T22.35, 2014-RV-15.16.3-1, 2014-RV-15.41.3-1,
*>    RV-15.17.4-1, 2014-RV-15.74.3-1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> ISO §2023:15.45.4, §2023:15.17.3, §2023:15.79.4 — the wide-value members (fix-queue PB65).
      *> INTEGER-OF-BOOLEAN r1b is "the unsigned binary value" of the bit configuration — a 64-one-bit
      *> item is 2^64−1 = 18446744073709551615 (the old signed-long accumulator returned the EC default
      *> 0 at its inherited 63-bit cap). COMBINED-DATETIME's fold now carries the same guard prologue
      *> as FORMATTED-DATETIME: argument-1 = 0 violates §2023:15.17.3 AR1 (§2023:15.5.2 integer-date range) and
      *> argument-2 = 86400 violates r2 (standard numeric time form, LEAP-SECOND OFF) — EC default 0;
      *> the legal control is 143951 + 45296.3/100000. And SECONDS-FROM-FORMATTED-TIME at TEN
      *> fractional digits is exact (§2023:15.79.4 RV1) — the 32-bit subfield accumulator wrapped modulo
      *> 2^32 at the first width past nine.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65WIDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B64 PIC 1(64) USAGE BIT VALUE
          B"1111111111111111111111111111111111111111111111111111111111111111".
       01 R20 PIC 9(20).
       01 CD  PIC 9(7)V9(5).
       01 SF  PIC S9(5)V9(10) SIGN LEADING SEPARATE.
01  R20-E PIC ZZZZZZZZZZZZZZZZZZZ9.
01  CD-E PIC ZZZZZZ9.99999.
01  SF-E PIC +99999.9999999999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R20 = FUNCTION INTEGER-OF-BOOLEAN(B64)
           MOVE R20 TO R20-E
           DISPLAY "B64=" R20-E
           COMPUTE CD = FUNCTION COMBINED-DATETIME(143951, 45296.3)
           MOVE CD TO CD-E
           DISPLAY "CDO=" CD-E
           COMPUTE SF = FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "hh:mm:ss.sssssssss", "12:34:56.300000000")
           MOVE SF TO SF-E
           DISPLAY "SF=" SF-E
           STOP RUN.

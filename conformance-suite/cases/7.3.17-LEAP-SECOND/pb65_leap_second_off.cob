*>--- conformance-case
*> id: pb65_leap_second_off
*> rules: [GR-7.3.17.4-5, GR-7.3.17.4-7, AR-15.79.3-4, RV-15.92.4-1,
*>    DOC-A.1-112, 2014-DOC-A.1-103, 2014-GR-7.3.15.3-7,
*>    2014-GR-7.3.15.3-5, FMT-7.3.17.2, 2014-FMT-7.3.15.1,
*>    2014-AR-15.74.2-4, 2014-RV-15.85.3-1]
*> accept: {from: 2014}
*> source-format: free
*>---
       >>LEAP-SECOND OFF
      *> kb/Work PB65 — the OFF twin of pb65_leap_second_on (§2023:7.3.17.4 GR1: OFF
      *> is the implied default; GR5: standard numeric time form is [0, 86,400);
      *> §2023:15.3.3.3's seconds subfield is 00..59). "235960" is invalid — an
      *> EC-ARGUMENT-FUNCTION and the §2023:15.3 default returned value (0 / spaces),
      *> and TEST-FORMATTED-DATETIME reports position 5 (the first character at
      *> which the error can be determined — a '6' in the tens of seconds).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65LEAPOFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(6)V99.
       01 T  PIC 99.
       01 S  PIC X(15).
       01 C  PIC 9(7)V9(5).
01  R-E PIC ZZZZZ9.99.
01  T-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss", "235959").
           MOVE R TO R-E
           DISPLAY "T2 SFFT(235959)=" R-E.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME("hhmmss", "235960").
           MOVE T TO T-E
           DISPLAY "T3 TFD(235960)=" T-E.
           MOVE FUNCTION FORMATTED-TIME("hhmmss", 86399) TO S.
           DISPLAY "T6 FT(86399)=[" S "]".
           STOP RUN.

      *>--- conformance-case
      *> id: w85_pb7151_accept_formats
      *> rules: [1985-FMT-VI.6.5.2, 1985-GR-VI.6.5.4-1,
      *>    1985-GR-VI.6.5.4-5, 1985-GR-VI.1.2-p1, 1985-GR-VI.1.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *> stdin: w85_pb7151_accept_formats.in
      *>---
      *> Format 1 with no FROM phrase (GR5: the standard device,
      *> the program's standard input) and every arm of format 2.
      *> GR1: the transferred data replaces the content: QQQQQ
      *> becomes HELLO (GR4 a/b: the leftmost characters, whatever
      *> the transfer size). Format 2: DATE, DAY, DAY-OF-WEEK and
      *> TIME are read and only relations GR7-GR10 fix are shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85ACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN       PIC X(5) VALUE "QQQQQ".
       01  WS-DATE     PIC 9(6) VALUE ZERO.
       01  WS-DATE-R REDEFINES WS-DATE.
           05  WS-YY   PIC 99.
           05  WS-MM   PIC 99.
           05  WS-DD   PIC 99.
       01  WS-DAY      PIC 9(5) VALUE ZERO.
       01  WS-DAY-R REDEFINES WS-DAY.
           05  WS-DYY  PIC 99.
           05  WS-DDD  PIC 999.
       01  WS-DOW      PIC 9 VALUE ZERO.
       01  WS-TIME     PIC 9(8) VALUE 99999999.
       01  WS-TIME-R REDEFINES WS-TIME.
           05  WS-HH   PIC 99.
           05  WS-MI   PIC 99.
           05  WS-SS   PIC 99.
           05  WS-HS   PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-IN.
           DISPLAY "IN=" WS-IN.
           ACCEPT WS-DATE FROM DATE.
           IF WS-MM > 0 AND WS-MM < 13 AND WS-DD > 0 AND WS-DD < 32
               DISPLAY "DATE OK"
           ELSE
               DISPLAY "DATE BAD".
           ACCEPT WS-DAY FROM DAY.
           IF WS-DDD > 0 AND WS-DDD < 367
               DISPLAY "DAY OK"
           ELSE
               DISPLAY "DAY BAD".
           ACCEPT WS-DOW FROM DAY-OF-WEEK.
           IF WS-DOW > 0 AND WS-DOW < 8
               DISPLAY "DAY-OF-WEEK OK"
           ELSE
               DISPLAY "DAY-OF-WEEK BAD".
           ACCEPT WS-TIME FROM TIME.
           IF WS-HH < 24 AND WS-MI < 60 AND WS-SS < 60
               DISPLAY "TIME OK"
           ELSE
               DISPLAY "TIME BAD".
           STOP RUN.

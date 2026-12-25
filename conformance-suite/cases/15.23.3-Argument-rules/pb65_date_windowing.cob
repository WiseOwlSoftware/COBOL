*>--- conformance-case
*> id: pb65_date_windowing
*> rules: [AR-15.23.3-4, AR-15.23.3-6, AR-15.25.3-4,
*>    AR-15.25.3-6, RV-15.25.4-1, AR-15.100.3-4, AR-15.100.3-6,
*>    RV-15.23.1-p1, RV-15.25.1-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.23.1: DATE-TO-YYYYMMDD converts argument-1 from the form YYmmdd to the form YYYYmmdd. Argument-2 "defines the
*> ending year of a 100-year interval", added to argument-3.
*> DATE-TO-YYYYMMDD(851003, 10, 1900): the interval ends with 1910, 10 is less than 85, so the year is 1885.
*> DAY-TO-YYYYDDD(85365, 10, 1900) in the same way is 1885365 and YEAR-TO-YYYY(50, 10, 1900) is 1850. Argument-3 is above 1600
*> and the sum of argument-2 and argument-3 between 1700 and 10000 (§2023:15.100.3, §2023:15.23.3, §2023:15.25.3 AR4 and AR6).
*> A compiler that adds argument-2 to the year at the time of execution
*> gives a year of this century or the last one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65DATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D8 PIC 9(8).
       01 D7 PIC 9(7).
       01 Y4 PIC 9(4).
01  D8-E PIC ZZZZZZZ9.
01  Y4-E PIC ZZZ9.
01  D7-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE D8 = FUNCTION DATE-TO-YYYYMMDD(851003, 10, 1900)
           MOVE D8 TO D8-E
           DISPLAY "OK-A3=" D8-E
           COMPUTE Y4 = FUNCTION YEAR-TO-YYYY(50, 10, 1900)
           MOVE Y4 TO Y4-E
           DISPLAY "YY-A3=" Y4-E
           COMPUTE D7 = FUNCTION DAY-TO-YYYYDDD(85365, 10, 1900)
           MOVE D7 TO D7-E
           DISPLAY "DD-A3=" D7-E
           STOP RUN.

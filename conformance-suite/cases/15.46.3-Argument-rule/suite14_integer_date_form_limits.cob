      *>--- conformance-case
      *> id: suite14_integer_date_form_limits
      *> rules: [AR-15.46.3-1, AR-15.22.3-1, 2014-AR-15.19.2-1,
      *>    2014-AR-15.21.2-1, 2014-AR-15.42.2-1, 2014-AR-15.43.2-1,
      *>    AR-15.47.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The first and the last date of the integer date form
      *> (§2014:15.5.2, §2023:15.5.2): 1 is 1601-01-01 and 3,067,671 is
      *> 9999-12-31, which is day 365 of 9999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14IDFL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DAYS             PIC 9(8).
       01  WS-W                PIC 9(9).
       01  WS-DAYS-E PIC ZZZZZZZ9.
       01  WS-W-E PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DATE (99991231).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DATE (16010101).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-DAYS = FUNCTION INTEGER-OF-DAY (9999365).
           MOVE WS-DAYS TO WS-DAYS-E
           DISPLAY WS-DAYS-E.
           COMPUTE WS-W = FUNCTION DATE-OF-INTEGER (3067671).
           MOVE WS-W TO WS-W-E
           DISPLAY WS-W-E.
           COMPUTE WS-W = FUNCTION DATE-OF-INTEGER (1).
           MOVE WS-W TO WS-W-E
           DISPLAY WS-W-E.
           COMPUTE WS-W = FUNCTION DAY-OF-INTEGER (3067671).
           MOVE WS-W TO WS-W-E
           DISPLAY WS-W-E.
           STOP RUN.

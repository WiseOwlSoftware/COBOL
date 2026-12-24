      *>--- conformance-case
      *> id: suite23_leap_second_on_seconds
      *> rules: [GR-7.3.17.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.4 GR2: "When ON is specified or implied, the
      *> implementor defines whether a value greater than 59 may be
      *> reported in the seconds position of the value returned from"
      *> ACCEPT with the TIME phrase, CURRENT-DATE,
      *> FORMATTED-CURRENT-DATE and WHEN-COMPILED. So with ON the
      *> program is translated, each of the four returns a value, and
      *> its seconds are digits; whatever the implementor chose, they
      *> are no more than 60, the largest seconds subfield with ON
      *> (GR6).
      *> Fails if the directive with ON is refused, or if one of the
      *> four returns seconds that are no number from 0 through 60.
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23LEAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-TIME.
          05 FILLER PIC 9(4).
          05 W-TIME-S PIC 99.
          05 FILLER PIC 99.
       01 W-DATE.
          05 FILLER PIC X(12).
          05 W-DATE-S PIC 99.
          05 FILLER PIC X(7).
       01 W-FORM.
          05 FILLER PIC X(13).
          05 W-FORM-S PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT W-TIME FROM TIME
           IF W-TIME-S IS NUMERIC AND W-TIME-S < 61
               DISPLAY "TIME"
           ELSE
               DISPLAY "TIME WRONG"
           END-IF
           MOVE FUNCTION CURRENT-DATE TO W-DATE
           IF W-DATE-S IS NUMERIC AND W-DATE-S < 61
               DISPLAY "CURRENT-DATE"
           ELSE
               DISPLAY "CURRENT-DATE WRONG"
           END-IF
           MOVE FUNCTION FORMATTED-CURRENT-DATE("YYYYMMDDThhmmss")
               TO W-FORM
           IF W-FORM-S IS NUMERIC AND W-FORM-S < 61
               DISPLAY "FORMATTED-CURRENT-DATE"
           ELSE
               DISPLAY "FORMATTED-CURRENT-DATE WRONG"
           END-IF
           MOVE FUNCTION WHEN-COMPILED TO W-DATE
           IF W-DATE-S IS NUMERIC AND W-DATE-S < 61
               DISPLAY "WHEN-COMPILED"
           ELSE
               DISPLAY "WHEN-COMPILED WRONG"
           END-IF
           STOP RUN.

      *>--- conformance-case
      *> id: locale_time_from_seconds_of_default_locales
      *> rules: [RV-15.54.4-1, RV-15.54.4-2, RV-15.54.4-3,
      *>    2014-RV-15.50.3-1, 2014-RV-15.50.3-2, 2014-RV-15.50.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.50.3 RV1: without locale-name-1 "the current locale
      *> is used". RV2: the value holds the "hours, minutes, and
      *> seconds of the time specified by argument-1 in the
      *> culturally-appropriate format indicated in the locale by
      *> locale field t_fmt". RV3: "The length of the returned value
      *> depends on the format indicated in the locale."
      *>
      *> What a locale's t_fmt says is the implementor's, so no
      *> formatted time is shown. LOCALE-TIME returns the time of a
      *> string hhmmss in the t_fmt of the same locale (§2014:15.49.3
      *> RV2): the two functions give one value, of one length, for one
      *> time. 45296 seconds are 12:34:56. SECONDS and MINUTES: so they
      *> do of a time one second and one minute later. CURRENT: the
      *> value follows SET LOCALE to the other default locale and back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-SYS PIC X(60).
       01  T-A PIC X(60).
       01  T-B PIC X(60).
       01  L-A PIC 9(4).
       01  L-B PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT.
           DISPLAY "SYSTEM DEFAULT".
           PERFORM COMPARE-BOTH.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (45296) TO T-SYS.
           SET LOCALE LC_ALL TO USER-DEFAULT.
           DISPLAY "USER DEFAULT".
           PERFORM COMPARE-BOTH.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (45296) TO T-A.
           IF T-A = T-SYS
               DISPLAY "CURRENT OK"
           ELSE
               DISPLAY "CURRENT WRONG".
           STOP RUN.
       COMPARE-BOTH.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (45296) TO T-A.
           MOVE FUNCTION LOCALE-TIME ("123456") TO T-B.
           IF T-A = T-B
               DISPLAY "VALUE OK"
           ELSE
               DISPLAY "VALUE WRONG".
           COMPUTE L-A = FUNCTION LENGTH
               (FUNCTION LOCALE-TIME-FROM-SECONDS (45296)).
           COMPUTE L-B = FUNCTION LENGTH
               (FUNCTION LOCALE-TIME ("123456")).
           IF L-A = L-B AND L-A > 0
               DISPLAY "LENGTH OK"
           ELSE
               DISPLAY "LENGTH WRONG".
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (45297) TO T-A.
           MOVE FUNCTION LOCALE-TIME ("123457") TO T-B.
           IF T-A = T-B
               DISPLAY "SECONDS OK"
           ELSE
               DISPLAY "SECONDS WRONG".
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (45356) TO T-A.
           MOVE FUNCTION LOCALE-TIME ("123556") TO T-B.
           IF T-A = T-B
               DISPLAY "MINUTES OK"
           ELSE
               DISPLAY "MINUTES WRONG".

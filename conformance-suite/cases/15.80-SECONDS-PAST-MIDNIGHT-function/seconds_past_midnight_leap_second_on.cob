      *>--- conformance-case
      *> id: seconds_past_midnight_leap_second_on
      *> rules: [RV-15.80.3-4, RV-15.80.1-p2, 2014-RV-15.75.2-4,
      *>    2014-RV-15.75-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.75.2 RV4: "The implementor shall specify whether the
      *> returned value may be greater than or equal to 86,400 when the
      *> LEAP-SECOND directive with the ON phrase is in effect."
      *> §2014:15.75 p2: "The type of this function is numeric."
      *>
      *> Whichever the implementor specifies, a value of standard
      *> numeric time form with ON in effect "shall be greater than or
      *> equal to zero and less than 86,401" (§2014:7.3.15.3 GR4). The
      *> function is numeric, so it stands in an arithmetic expression.
      *> The program shows only that the value lies in that range,
      *> before and after the operation.
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E29.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC S9(6)V9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE S = FUNCTION SECONDS-PAST-MIDNIGHT.
           IF S >= 0 AND S < 86401
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT OF RANGE".
           COMPUTE S = FUNCTION SECONDS-PAST-MIDNIGHT - 86401.
           IF S >= -86401 AND S < 0
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT OF RANGE".
           STOP RUN.

      *>--- conformance-case
      *> id: r85-accept-from-time-of-day
      *> rules: [1985-GR-VI.6.5.4-9]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.5.4 GR9: "TIME is based on elapsed time after
      *> midnight on a 24-hour clock basis - thus, 2:41 p. m. would be
      *> expressed as 14410000."
      *> The hours, minutes and seconds of TIME are not less than those
      *> of a CURRENT-DATE taken before it and not greater than those
      *> of one taken after it. When midnight passes between the two,
      *> the three are taken again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ACTI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1.
           05  D1-DATE PIC X(8).
           05  D1-TIME PIC 9(6).
           05  FILLER PIC X(7).
       01  D2.
           05  D2-DATE PIC X(8).
           05  D2-TIME PIC 9(6).
           05  FILLER PIC X(7).
       01  T PIC 9(8).
       01  TX REDEFINES T.
           05  T-TIME PIC 9(6).
           05  FILLER PIC X(2).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION CURRENT-DATE TO D1.
           ACCEPT T FROM TIME.
           MOVE FUNCTION CURRENT-DATE TO D2.
           IF D1-DATE NOT = D2-DATE GO TO P1.
           IF T-TIME NOT < D1-TIME AND T-TIME NOT > D2-TIME
               DISPLAY "THE TIME OF DAY"
           ELSE
               DISPLAY "TIME " TX " CLOCK " D1 " TO " D2.
           STOP RUN.

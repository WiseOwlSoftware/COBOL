      *>--- conformance-case
      *> id: GR-14_9_39_4-33
      *> rules: [GR-14.9.39.4-33,
      *>    2014-GR-14.9.35.3-33,
      *>    2014-FMT-14.9.35.1,
      *>    FMT-14.9.39.2,
      *>    GR-14.9.39.1-p1]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR33 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the SET statement's numeric-content form is
      *> Format 15, SET CONTENT OF identifier-14 TO ... (§2023:14.9.39.2
      *> Format 15); without CONTENT OF the word is a reserved word
      *> where an identifier is required. Its SIGN phrase is SIGN
      *> NEGATIVE, with no IS.
      *> The infinity with SIGN POSITIVE follows the negative one, so a
      *> statement that takes every SIGN phrase for SIGN NEGATIVE, or
      *> that leaves the sign, fails. So does the form without SIGN that
      *> keeps the sign of an item that is negative.
      *> that leaves the sign, fails.
      *> The last statements set an infinity without the phrase over a
      *> negative one: "otherwise the sign is positive", so a statement
      *> that keeps the former sign fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETINF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64.
       01 G USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
           MOVE 1.0E+30 TO G
           SET CONTENT OF F TO FLOAT-INFINITY
           IF F IS POSITIVE
              DISPLAY "PLAIN POSITIVE"
           ELSE
              DISPLAY "PLAIN NOT POSITIVE"
           END-IF
           IF F > G
              DISPLAY "PLAIN GREATER"
           ELSE
              DISPLAY "PLAIN NOT GREATER"
           END-IF
           SET CONTENT OF F TO FLOAT-INFINITY SIGN NEGATIVE
           IF F IS NEGATIVE
              DISPLAY "SIGNED NEGATIVE"
           ELSE
              DISPLAY "SIGNED NOT NEGATIVE"
           END-IF
           MOVE -1.0E+30 TO G
           IF F < G
              DISPLAY "SIGNED LESS"
           ELSE
              DISPLAY "SIGNED NOT LESS"
           END-IF
           SET CONTENT OF F TO FLOAT-INFINITY
           IF F IS POSITIVE AND F > G
              DISPLAY "PLAIN AGAIN POSITIVE"
           ELSE
              DISPLAY "SIGN KEPT"
           END-IF
           SET CONTENT OF F TO FLOAT-INFINITY SIGN NEGATIVE
           SET CONTENT OF F TO FLOAT-INFINITY SIGN POSITIVE
           IF F IS POSITIVE AND F > G
              DISPLAY "SIGNED POSITIVE"
           ELSE
              DISPLAY "SIGNED NOT POSITIVE"
           END-IF
           SET CONTENT OF F TO FLOAT-INFINITY SIGN NEGATIVE
           SET CONTENT OF F TO FLOAT-INFINITY
           IF F IS POSITIVE
              DISPLAY "PLAIN AFTER NEGATIVE POSITIVE"
           ELSE
              DISPLAY "PLAIN AFTER NEGATIVE NOT POSITIVE"
           END-IF
           STOP RUN.

*>--- conformance-case
*> id: pb255_test_formatted_datetime_bounds
*> rules: [RV-15.92.4-1, GR-15.3.3.6.2-p4, GR-15.3.3.6.2-p3,
*>    2014-GR-15.3.1.2.5-p3, 2014-GR-15.3.1.2.5-p4,
*>    2014-RV-15.6-T22.79, 2014-FMT-15.85.1, 2014-RV-15.85.3-1,
*>    2014-AR-15.85.2-2, RV-15.6-T21.86, AR-15.92.3-2]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB255 - FUNCTION TEST-FORMATTED-DATETIME, ISO 15.92.4 r1: "If no format problems or range
      *> problems occur during the evaluation of argument-2 according to the format in argument-1, the value
      *> returned is zero. Otherwise, the value returned is the ordinal character position at which the first
      *> error in argument-2 was detected." Each leg names the clause that fixes its RANGE.
      *>
      *> OFFH and OFFM - THE OFFSET SUBFIELD BOUNDS. The offset-hours and offset-minutes ranges are NOT
      *> 15.3.3.3's: that clause governs the COMMON TIME format by its own words ("the minutes subfield of the
      *> data (corresponding to mm in a common time format)"). The offset subfields are 15.3.3.6.2's - "The
      *> offset-hours subfield of the data associated with a basic or extended offset time format shall contain
      *> a value from 00 to 23 inclusive" / "... offset-minutes ... from 00 to 59 inclusive". The bounds happen
      *> to coincide with the common-time ones, which is exactly why one shared arm could carry an unverified
      *> justification unnoticed; these two legs are the measurement.
      *>   Format 'hhmmss+hhmm' (15.3.3.6.1: a plus sign, two lowercase h, two lowercase m) is 11 characters.
      *>   OFFH: "121500+2530" - offset-hours "25" at positions 8-9. The analyzer narrows per DIGIT: at '2'
      *>         the interval is [20,29], which straddles 23 and proves nothing; at '5' it is [25,25] and
      *>         25 > 23, so the first position at which the error can be determined is 9.
      *>   OFFM: "121500+0560" - offset-hours "05" is valid; offset-minutes "60" at positions 10-11. At '6'
      *>         the interval is [60,69] and 60 > 59, so the answer is 10 - the FIRST of the two digits.
      *>   OFF0: "121500+0530" - a wholly valid basic offset time: 0.
      *>   OFXM and OFX0: the extended format 'hh:mm:ss+hh:mm'. In "12:15:00+05:60" the digit '6' of the
      *>         offset-minutes stands at position 13; "12:15:00+05:59" is valid: 0.
      *>
      *>   CMBH and CMBT: a combined format; the position counts from the start of argument-2, not of its time
      *>         part. "19950215T240000" - hours "24" at positions 10-11, and 24 > 23 shows at the '4': 11.
      *>         "19950215 123456" - a space at position 9, where the format has the T: 9.
      *>
      *>   LONG and SHRT: the format YYYYMMDD has 8 positions. "202402291" has a character more, in error at 9;
      *>         "2024022" ends before the second digit of the day, which is missing at position 8.
      *>
      *> NOTE - the 15.92.4 NOTE's own examples are written in LOWERCASE ('yyyymmdd'), which 15.3.1.2 does not
      *> admit ("four uppercase 'Y' characters ...") and this compiler rejects at bind time; the formats here
      *> are spelled in uppercase, and docs/CONFORMANCE.md D-TFD2 records that substitution.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB255TFDBOUNDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D-OFFH PIC X(11) VALUE "121500+2530".
       01 D-OFFM PIC X(11) VALUE "121500+0560".
       01 D-OFF0 PIC X(11) VALUE "121500+0530".
       01 W-R    PIC 9(3).
       01  W-R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W-R =
               FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm" D-OFFH)
           MOVE W-R TO W-R-E
           DISPLAY "OFFH=" W-R-E
           COMPUTE W-R =
               FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm" D-OFFM)
           MOVE W-R TO W-R-E
           DISPLAY "OFFM=" W-R-E
           COMPUTE W-R =
               FUNCTION TEST-FORMATTED-DATETIME("hhmmss+hhmm" D-OFF0)
           MOVE W-R TO W-R-E
           DISPLAY "OFF0=" W-R-E
           COMPUTE W-R = FUNCTION TEST-FORMATTED-DATETIME
               ("hh:mm:ss+hh:mm" "12:15:00+05:60")
           MOVE W-R TO W-R-E
           DISPLAY "OFXM=" W-R-E
           COMPUTE W-R = FUNCTION TEST-FORMATTED-DATETIME
               ("hh:mm:ss+hh:mm" "12:15:00+05:59")
           MOVE W-R TO W-R-E
           DISPLAY "OFX0=" W-R-E
           COMPUTE W-R = FUNCTION TEST-FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" "19950215T240000")
           MOVE W-R TO W-R-E
           DISPLAY "CMBH=" W-R-E
           COMPUTE W-R = FUNCTION TEST-FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" "19950215 123456")
           MOVE W-R TO W-R-E
           DISPLAY "CMBT=" W-R-E
           COMPUTE W-R = FUNCTION TEST-FORMATTED-DATETIME
               ("YYYYMMDD" "202402291")
           MOVE W-R TO W-R-E
           DISPLAY "LONG=" W-R-E
           COMPUTE W-R = FUNCTION TEST-FORMATTED-DATETIME
               ("YYYYMMDD" "2024022")
           MOVE W-R TO W-R-E
           DISPLAY "SHRT=" W-R-E
           STOP RUN.

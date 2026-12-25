      *>--- conformance-case
      *> id: offset_hours_bounds
      *> rules: [GR-15.3.3.6.2-p3, 2014-GR-15.3.1.2.5-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.6.2 p3 (GR-15.3.3.6.2-p3): "The
      *> offset-hours subfield of the data associated with a basic or
      *> extended offset time format shall contain a value from 00 to 23
      *> inclusive."
      *> Offset hours 24 is rejected at its position and 23 accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss+hhmm" "121500+2400")
           DISPLAY R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss+hhmm" "121500+2359")
           DISPLAY R
           STOP RUN.

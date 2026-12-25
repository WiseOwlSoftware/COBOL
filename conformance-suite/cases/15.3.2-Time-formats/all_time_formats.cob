      *>--- conformance-case
      *> id: all_time_formats
      *> rules: [GR-15.3.2-p1, 2014-GR-15.3.1.2-p1, 2014-GR-15.3.1.2.1.1-p1, GR-15.3.3.1-p1, 2014-GR-15.3.1.2.1.1-p2, GR-15.3.3.1-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.2 p1 (GR-15.3.2-p1): "COBOL
      *> supports four formats for local time of day (local time), four
      *> formats for UTC (Coordinated Universal Time) (UTC time), and
      *> four formats for local time with offset from UTC (offset
      *> time)."
      *> All twelve time formats are written, the fractional-seconds UTC
      *> and offset ones included.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.
       01 S PIC X(30).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME(
               "hhmmss" 45296) TO S
           DISPLAY "F1=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hh:mm:ss" 45296) TO S
           DISPLAY "F2=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hhmmss.ss" 45296) TO S
           DISPLAY "F3=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hh:mm:ss.ss" 45296) TO S
           DISPLAY "F4=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hhmmssZ" 45296) TO S
           DISPLAY "F5=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hh:mm:ssZ" 45296) TO S
           DISPLAY "F6=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hhmmss.ssZ" 45296) TO S
           DISPLAY "F7=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hh:mm:ss.ssZ" 45296) TO S
           DISPLAY "F8=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hhmmss+hhmm" 45296) TO S
           DISPLAY "F9=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hh:mm:ss+hh:mm" 45296) TO S
           DISPLAY "F10=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hhmmss.ss+hhmm" 45296) TO S
           DISPLAY "F11=[" S "]"
           MOVE FUNCTION FORMATTED-TIME(
               "hh:mm:ss.ss+hh:mm" 45296) TO S
           DISPLAY "F12=[" S "]"
           STOP RUN.

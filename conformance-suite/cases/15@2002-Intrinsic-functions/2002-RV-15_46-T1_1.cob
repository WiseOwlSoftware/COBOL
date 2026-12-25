      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_1
      *> rules: [2002-RV-15.54-p1, 2002-RV-15.54-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> NUMVAL returns the numeric value an alphanumeric argument
      *> represents (§2002:15.54 p1 and p2), leading and trailing
      *> spaces ignored. Of type integer the line is 13.0; of type
      *> alphanumeric the COMPUTE is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1546.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT   PIC X(6) VALUE " 12.5 ".
       01 WS-RESULT PIC 99.9.
       PROCEDURE DIVISION.
           COMPUTE WS-RESULT = FUNCTION NUMVAL(WS-TEXT) + 1
           DISPLAY WS-RESULT
           STOP RUN.

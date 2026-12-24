*>--- conformance-case
*> id: suite14_length_physical
*> rules: [RV-15.50.4-8, FMT-15.50.2, RV-15.6-T21.44,
*>    2014-RV-15.6-T22.40, 2014-FMT-15.46.1, 2014-RV-15.46.3-8]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
      *> FUNCTION LENGTH with the PHYSICAL argument (§2014:15.46.3 RV8,
      *> §2023:15.50.4 RV8). For an argument located where it is defined,
      *> the value is the one without PHYSICAL. Whether a variable-length
      *> group is located there is the implementor's, so PHYSICAL is
      *> written only with fixed-length arguments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LPHY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FIX.
          05 F1 PIC X(4).
          05 F2 PIC X(6).
       01 WS-VAR.
          05 V1 PIC X(4).
          05 VD PIC X DYNAMIC LENGTH.
       01 WS-NAME PIC X(20).
       01 R PIC 9(4).
01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION LENGTH(WS-FIX PHYSICAL)
           MOVE R TO R-E
           DISPLAY "FIXPHYS=" R-E
           COMPUTE R = FUNCTION LENGTH(WS-FIX)
           MOVE R TO R-E
           DISPLAY "FIXPLAIN=" R-E
           MOVE "XYZ" TO VD
           COMPUTE R = FUNCTION LENGTH(WS-VAR)
           MOVE R TO R-E
           DISPLAY "VARPLAIN=" R-E
           COMPUTE R = FUNCTION LENGTH(WS-NAME(1:5) PHYSICAL)
           MOVE R TO R-E
           DISPLAY "RMPHYS=" R-E
           STOP RUN.

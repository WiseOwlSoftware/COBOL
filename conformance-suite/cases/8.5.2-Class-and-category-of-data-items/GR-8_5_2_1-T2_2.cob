      *>--- conformance-case
      *> id: GR-8_5_2_1-T2_2
      *> rules: [GR-8.5.2.1-T2.2, 2002-GR-8.5.2-p6, 2014-GR-8.5.2-p6,
      *>    GR-8.5.2.1-p6, 2002-AR-15.2-2, 2014-AR-15.3-2, AR-15.3-2,
      *>    2002-GR-8.5.2-T3.2, 2014-GR-8.5.2-T3.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.1. Table 2: numeric-edited, alphanumeric-edited and alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N23CLASS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AE PIC XBX.
       01 NE PIC ZZ9.
       01 AA PIC X(3) VALUE "abc".
       01 AZ PIC A(3) VALUE "def".
       PROCEDURE DIVISION.
           MOVE "ab" TO AE
           MOVE 5 TO NE
           IF NE = "  5" DISPLAY "NED ALNUM" END-IF
           DISPLAY "[" FUNCTION UPPER-CASE(AE) "]"
           DISPLAY "[" FUNCTION UPPER-CASE(AA) "]"
           DISPLAY "[" FUNCTION UPPER-CASE(AZ) "]"
           STOP RUN.

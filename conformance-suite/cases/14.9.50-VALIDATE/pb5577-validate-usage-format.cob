      *>--- conformance-case
      *> id: pb5577-validate-usage-format
      *> rules: [GR-14.9.50.4-6, DOC-A.1-86, GR-13.18.60.4-3, GR-13.18.40.4-15,
      *>    2014-GR-13.18.60.3-3, 2014-GR-13.18.40.3-14,
      *>    2014-DOC-A.1-79, 2014-GR-14.9.46.3-6]
      *> accept: {from: 2002}
      *> portable: unverified
      *> requires: [A.3-15, A.3-16, A.3-22, A.3-23, A.4.14]
      *> source-format: fixed
      *>---
      *> NOT PORTABLE: which contents of a BINARY or PACKED-DECIMAL item
      *> are invalid on format is implementor-defined (§2023:13.18.60.4
      *> GR3, §2002:13.16.58.3 GR3), and every flag shown rests on it.
      *> ISO §2023:13.18.60.4 GR3: "Rules for compatibility are
      *> implementor-defined. Failure of this check results in the setting
      *> of the data item's internal indicator to invalid on format."
      *> §2023:13.18.40.4 GR15: for binary or packed-decimal usage "the
      *> unused portion of the hardware allocation is checked to contain
      *> only the value zero". The rules are docs/CONFORMANCE.md section 7
      *> item 86 (Annex A.1 item 86):
      *>  - BINARY PIC 9(3) (2 bytes, big-endian, section 7 item 205):
      *>    1000 lies beyond the 999 the PICTURE admits, so it is invalid
      *>    on format; 16 is valid.
      *>  - PACKED-DECIMAL PIC S9(3): +999 is valid; a digit half-byte A
      *>    is invalid on format.
      *>  - BINARY-LONG UNSIGNED: every bit pattern is a value, valid.
      *>  - FLOAT-LONG: every bit pattern is valid, a NaN included.
      *>  - PIC N(2): a national item takes any content, valid.
      *> Each flag is "E" when its VALIDATE-STATUS ERROR phrase takes
      *> effect (§2023:13.18.62.4 GR2) and space otherwise (GR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 B PIC 9(3) BINARY.
          05 P PIC S9(3) PACKED-DECIMAL.
          05 BL BINARY-LONG UNSIGNED.
          05 F FLOAT-LONG.
          05 N PIC N(2).
       01 X1 REDEFINES R1 PIC X(16).
       01 MS.
          05 MB PIC X VALIDATE-STATUS "E" WHEN ERROR FOR B.
          05 MP PIC X VALIDATE-STATUS "E" WHEN ERROR FOR P.
          05 ML PIC X VALIDATE-STATUS "E" WHEN ERROR FOR BL.
          05 MF PIC X VALIDATE-STATUS "E" WHEN ERROR FOR F.
          05 MN PIC X VALIDATE-STATUS "E" WHEN ERROR FOR N.
       PROCEDURE DIVISION.
           MOVE N"AB" TO N
           MOVE X"03E8" TO X1 (1:2)
           MOVE X"999C" TO X1 (3:2)
           MOVE X"FFFFFFFF" TO X1 (5:4)
           MOVE X"7FF8000000000000" TO X1 (9:8)
           VALIDATE R1
           DISPLAY "[" MS "]"
           MOVE X"0010" TO X1 (1:2)
           MOVE X"12AC" TO X1 (3:2)
           VALIDATE R1
           DISPLAY "[" MS "]"
           STOP RUN.

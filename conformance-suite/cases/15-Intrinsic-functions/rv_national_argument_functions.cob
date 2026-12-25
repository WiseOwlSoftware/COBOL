      *>--- conformance-case
      *> id: rv_national_argument_functions
      *> rules: [RV-15.12.1-T1.2, RV-15.6-T21.61, RV-15.6-T21.63,
      *>    RV-15.6-T21.6, AR-15.12.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.6 Table 21, 15.12.1: NUMVAL and NUMVAL-F
      *> take national arguments, and BASECONVERT of one is national
      *> (FUNCTION DISPLAY-OF admits class national only).
      *> §2023:15.6 Table 21 NUMVAL and NUMVAL-F "Anum1 or Nat1";
      *> §2023:15.12.1 table: a national argument-1 makes BASECONVERT
      *> national, and DISPLAY-OF takes only class national
      *> (§2023:15.26.3 AR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVNATARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(6) VALUE N" 12.5 ".
       01 N2 PIC N(8) VALUE N"-2.5E+1".
       01 N3 PIC N(4) VALUE N"00FF".
       01 E  PIC -(4)9.99.
       01 X  PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION NUMVAL(N1) TO E
           DISPLAY "NUMVAL ITEM    [" E "]"
           MOVE FUNCTION NUMVAL(N"7.25") TO E
           DISPLAY "NUMVAL LITERAL [" E "]"
           MOVE FUNCTION NUMVAL-F(N2) TO E
           DISPLAY "NUMVAL-F ITEM  [" E "]"
           MOVE FUNCTION NUMVAL-F(N"1.5E-1") TO E
           DISPLAY "NUMVAL-F LIT   [" E "]"
           MOVE FUNCTION DISPLAY-OF(
               FUNCTION BASECONVERT(N3 16 10)) TO X
           DISPLAY "BASECONVERT    [" X "]"
           MOVE FUNCTION DISPLAY-OF(
               FUNCTION BASECONVERT(N"FF" 16 10)) TO X
           DISPLAY "BASECONVERT LIT[" X "]"
           STOP RUN.

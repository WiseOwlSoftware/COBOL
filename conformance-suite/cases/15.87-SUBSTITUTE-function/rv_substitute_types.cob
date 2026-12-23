      *>--- conformance-case
      *> id: rv_substitute_types
      *> rules: [RV-15.87.1-T1.1, RV-15.87.1-T1.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.87.1: of an alphabetic argument-1 the
      *> function is alphanumeric, so TEST-NUMVAL, which admits no
      *> alphabetic argument (15.93.3 AR1), takes it; of a national one
      *> it is national, the only class DISPLAY-OF takes (15.26.3 AR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVSUBT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL PIC A(4) VALUE "aXbX".
       01 NS PIC N(3) VALUE N"aXb".
       01 N PIC 9(4).
       01 E PIC Z9.
       01 X PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION TEST-NUMVAL(
             FUNCTION SUBSTITUTE(AL "a" "1" "X" " " "b" " "))
           MOVE N TO E
           DISPLAY "ALPHABETIC " E
           MOVE FUNCTION DISPLAY-OF(
             FUNCTION SUBSTITUTE(NS N"X" N"-")) TO X
           DISPLAY "NATIONAL " X
           STOP RUN.

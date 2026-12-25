      *>--- conformance-case
      *> id: 1989-RV-A_2_9_4-1
      *> rules: [1989-RV-A.2.9.4-1, 2014-FMT-12.3.6.1, 1985-FMT-VI.4.5.2,
      *>    2002-RV-15.13.3-2, 2014-RV-15.14.3-2, RV-15.15.4-2,
      *>    1989-RV-A.2.31.4-1, 1989-GR-A.2.31.1-p1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.9.4 RV1: of several characters at one position, the
      *> value is "that of the first literal specified for that
      *> character position in the ALPHABET clause" (§2002:15.13.3 RV2
      *> and §2014:15.14.3 RV2: "the first character defined for that
      *> character position"). Position 1 of MY-ALPHA holds Y, X and Z,
      *> in that order, so the value is Y: neither the lowest nor the
      *> highest of the three in the native order, nor the last one
      *> specified. Fails if one of those is returned.
      *> ORD returns "the ordinal position of argument-1 in the
      *> collating sequence for the program" (§1989:A.2.31.4 RV1): Z is
      *> at position 1 with Y and X, and A at position 2. Fails if ORD
      *> counts the literals of the clause: 3 and 4.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CHARTST.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. SUITE-COMPUTER.
000600 OBJECT-COMPUTER. SUITE-COMPUTER
000700     PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
000800 SPECIAL-NAMES.
000900     ALPHABET MY-ALPHA IS "Y" ALSO "X" ALSO "Z" "A".
001000 DATA DIVISION.
001100 WORKING-STORAGE SECTION.
001200 01  WS-CH PIC X.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     MOVE FUNCTION CHAR (1) TO WS-CH.
001600     DISPLAY WS-CH.
001610     IF FUNCTION ORD ("Z") = 1 DISPLAY "ORD OF Z IS 1".
001620     IF FUNCTION ORD ("A") = 2 DISPLAY "ORD OF A IS 2".
001700     STOP RUN.

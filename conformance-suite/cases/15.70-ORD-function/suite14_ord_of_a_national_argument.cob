      *>--- conformance-case
      *> id: suite14_ord_of_a_national_argument
      *> rules: [RV-15.70.4-2, 2002-RV-15.57.3-2, 2014-RV-15.65.3-2,
      *>    2002-RV-15.5-T22.52]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.65.3 RV2: "If the class of argument-1 is national,
      *> the returned value is the ordinal position of argument-1 in
      *> the current national program collating sequence."
      *> The national sequence begins F, E, D and the alphanumeric one
      *> D, E, F, so a national D is at position 3 where an
      *> alphanumeric D is at position 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ORDNL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS AL FOR NATIONAL IS NL.
       SPECIAL-NAMES.
           ALPHABET AL IS "D" "E" "F"
           ALPHABET NL FOR NATIONAL IS N"F" N"E" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P-ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION ORD (N"F") TO P-ED
           DISPLAY "NATIONAL F" P-ED
           MOVE FUNCTION ORD (N"D") TO P-ED
           DISPLAY "NATIONAL D" P-ED
           MOVE FUNCTION ORD ("D") TO P-ED
           DISPLAY "ALPHANUMERIC D" P-ED
           STOP RUN.

      *>--- conformance-case
      *> id: min_national_size_of_selected
      *> rules: [RV-15.63.4-3, 2002-RV-15.51.3-3, 2014-RV-15.59.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.63.4 RV3: "If the type of the function is alphanumeric
      *> or national, the size of the returned value is the same as the
      *> size of the selected argument-1." The national arm: "C" is less
      *> than "D", so MIN (NL NS) selects NS, 2 positions; "B" is less
      *> than "D", so MIN (NL NB) selects NB, 3 positions (the order B, C, D
      *> is the program's own, its national collating sequence). A result
      *> sized by the longest or the first argument shows 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINNATSZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NSEQ.
       SPECIAL-NAMES.
           ALPHABET NSEQ FOR NATIONAL IS N"B" N"C" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS  PIC N(2) VALUE N"C".
       01 NL  PIC N(5) VALUE N"D".
       01 NB  PIC N(3) VALUE N"B".
       01 L   PIC 99.
       01 E   PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH (FUNCTION MIN (NL NS)) TO L
           MOVE L TO E
           DISPLAY "N1=" E
           MOVE FUNCTION LENGTH (FUNCTION MIN (NL NB)) TO L
           MOVE L TO E
           DISPLAY "N2=" E
           STOP RUN.

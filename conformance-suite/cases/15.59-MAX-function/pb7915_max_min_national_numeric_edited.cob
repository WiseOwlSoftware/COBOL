      *>--- conformance-case
      *> id: pb7915_max_min_national_numeric_edited
      *> rules: [RV-15.59.1-T1.5, RV-15.63.1-T1.5, 2014-RV-15.55-T1.5,
      *>    2014-RV-15.59-T1.5, 2002-RV-15.47-T1.5, 2002-RV-15.51-T1.5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7915. The type of MAX and of MIN "depends upon the
      *> argument types", and Table 1 gives National for National
      *> (§2023:15.59.1, §2023:15.63.1; §2002:15.47, §2002:15.51). A
      *> numeric-edited item of usage national is of class national
      *> (Table 2: §2023:8.5.2.1, §2002:8.5.2), so MAX and MIN of
      *> such items are national functions.
      *> DISPLAY-OF takes an argument of class national alone, so each
      *> of its references is refused where the function is given the
      *> type alphanumeric.
      *> E1 holds " 7" and E2 "12". The first characters decide: a
      *> space is less than "1" in UCS-4, the national sequence, so MAX
      *> is "12" and MIN " 7". A comparison with N1 holding "AB" (each
      *> argument is of class national) gives "AB" as MAX and " 7" as
      *> MIN wherever the edited item stands. LENGTH counts two
      *> national positions.
      *> The pictures of CR1 and CR2 give "7CR" and "9  ": MAX "9  ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7915NATED.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE NAT-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1
           ALPHABET NAT-SEQUENCE FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC Z9 USAGE NATIONAL.
       01 E2 PIC Z9 USAGE NATIONAL.
       01 CR1 PIC 9CR USAGE NATIONAL.
       01 CR2 PIC 9CR USAGE NATIONAL.
       01 T.
          05 TE PIC Z9 USAGE NATIONAL OCCURS 3.
       01 N1 PIC N(2) VALUE N"AB".
       01 X PIC X(4).
       01 L PIC 9.
       01  L-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO E1
           MOVE 12 TO E2
           MOVE -7 TO CR1
           MOVE 9 TO CR2
           MOVE 5 TO TE (1)
           MOVE 31 TO TE (2)
           MOVE 14 TO TE (3)
           MOVE FUNCTION DISPLAY-OF (FUNCTION MAX (E1 E2)) TO X
           DISPLAY "MAX [" X "]"
           MOVE FUNCTION DISPLAY-OF (FUNCTION MIN (E1 E2)) TO X
           DISPLAY "MIN [" X "]"
           MOVE FUNCTION DISPLAY-OF (FUNCTION MAX (E2 N1)) TO X
           DISPLAY "MAX EDITED FIRST [" X "]"
           MOVE FUNCTION DISPLAY-OF (FUNCTION MIN (N1 E1)) TO X
           DISPLAY "MIN EDITED LAST [" X "]"
           MOVE FUNCTION DISPLAY-OF (FUNCTION MAX (CR1 CR2)) TO X
           DISPLAY "MAX CR [" X "]"
           MOVE FUNCTION DISPLAY-OF (FUNCTION MAX (TE (ALL))) TO X
           DISPLAY "MAX ALL [" X "]"
           MOVE FUNCTION DISPLAY-OF
             (FUNCTION MIN (FUNCTION MAX (E1 E2) N1)) TO X
           DISPLAY "NESTED [" X "]"
           COMPUTE L = FUNCTION LENGTH (FUNCTION MAX (E1 E2))
           MOVE L TO L-E
           DISPLAY "LENGTH " L-E
           STOP RUN.

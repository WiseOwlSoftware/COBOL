      *>--- conformance-case
      *> id: pb7915_national_numeric_edited_collating
      *> rules: [GR-12.3.6.4-9, GR-12.3.6.4-11, RV-15.59.4-1,
      *>    RV-15.63.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7915. "The alphanumeric program collating sequence
      *> and national program collating sequence are used to determine
      *> the truth value of any alphanumeric comparisons and national
      *> comparisons, respectively" (§2023:12.3.6.4 GR11,
      *> §2002:12.2.5.3 GR11). MAX, MIN, ORD-MAX and ORD-MIN compare
      *> by the rules for conditions (§2023:15.59.4 RV1), and items
      *> that are numeric-edited of usage national are of class
      *> national, so the national sequence orders them.
      *> REV-NAT puts "9" first and "1" next to last, so under it "35"
      *> is LESS than "12". The alphanumeric sequence is native, under
      *> which "35" is the greater: each line fails where the
      *> alphanumeric sequence is used. The two display items at the
      *> end are the control: "35" is the greater of those.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7915COLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS STD-SEQ
               FOR NATIONAL IS REV-NAT.
       SPECIAL-NAMES.
           ALPHABET STD-SEQ IS NATIVE
           ALPHABET REV-NAT FOR NATIONAL IS N"9876543210".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC Z9 USAGE NATIONAL.
       01 E2 PIC Z9 USAGE NATIONAL.
       01 D1 PIC Z9.
       01 D2 PIC Z9.
       01 X PIC X(2).
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO E1 D1
           MOVE 35 TO E2 D2
           IF E1 > E2 DISPLAY "RELATION 12 GREATER"
           ELSE DISPLAY "RELATION 35 GREATER" END-IF
           MOVE FUNCTION DISPLAY-OF (FUNCTION MAX (E1 E2)) TO X
           DISPLAY "MAX " X
           MOVE FUNCTION DISPLAY-OF (FUNCTION MIN (E1 E2)) TO X
           DISPLAY "MIN " X
           COMPUTE N = FUNCTION ORD-MAX (E1 E2)
           DISPLAY "ORD-MAX " N
           COMPUTE N = FUNCTION ORD-MIN (E1 E2)
           DISPLAY "ORD-MIN " N
           MOVE FUNCTION MAX (D1 D2) TO X
           DISPLAY "DISPLAY MAX " X
           COMPUTE N = FUNCTION ORD-MAX (D1 D2)
           DISPLAY "DISPLAY ORD-MAX " N
           STOP RUN.

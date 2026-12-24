      *>--- conformance-case
      *> id: pb5162_ord_numeric_edited_85
      *> rules: [1989-AR-A.2.31.3-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> kb/Work PB5162 - the 1989 ORD function asks for CLASS
      *> alphanumeric, which holds the numeric edited category.
      *>
      *> §1989:A.2.31.3 AR1 (cite.py --check): "Argument-1 must be
      *> one character in length and must be class alphabetic or
      *> alphanumeric"; §1985:IV.4.3.3: "The alphanumeric class
      *> includes the categories of alphanumeric edited, numeric
      *> edited, and alphanumeric (without editing)". A one-position
      *> PIC Z or PIC * item is numeric edited, so class
      *> alphanumeric, and is an ORD argument; §1989:A.2.31.4: the
      *> value is its ordinal position in the program collating
      *> sequence, here the native one (the code of the character
      *> plus 1, as ORD ("A") is 66). Z1 holds "7" (56), Z2 the
      *> check-protect "*" of a zero (43) and Z3 the space a
      *> zero-suppressed zero leaves (33). The program fails to
      *> compile if the 2002 CATEGORY rule (§2023:15.70.3 AR1;
      *> pb658-ord-numeric-edited-argument) is applied at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5162A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 9(3).
       01 Z1 PIC Z.
       01 Z2 PIC *.
       01 Z3 PIC Z.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO Z1.
           MOVE 0 TO Z2.
           MOVE 0 TO Z3.
           COMPUTE N = FUNCTION ORD (Z1).
           MOVE N TO N-E
           DISPLAY N-E.
           COMPUTE N = FUNCTION ORD (Z2).
           MOVE N TO N-E
           DISPLAY N-E.
           COMPUTE N = FUNCTION ORD (Z3).
           MOVE N TO N-E
           DISPLAY N-E.
           STOP RUN.

      *>--- conformance-case
      *> id: locale_compare_in_every_locale
      *> rules: [2002-FMT-15.40.1, 2002-AR-15.40.2-3,
      *>    2002-AR-15.40.2-4, 2002-RV-15.40.3-1,
      *>    2002-RV-15.40.3-2, 2002-RV-15.40.3-3,
      *>    2002-RV-15.40.3-4, 2002-RV-15.40.3-5,
      *>    2002-RV-15.40.3-6, 2014-FMT-15.47.1,
      *>    2014-AR-15.47.2-3, 2014-AR-15.47.2-4,
      *>    2014-RV-15.47.3-1, 2014-RV-15.47.3-2,
      *>    2014-RV-15.47.3-3, 2014-RV-15.47.3-4,
      *>    2014-RV-15.47.3-5, 2014-RV-15.47.3-6,
      *>    RV-15.51.4-2, RV-15.51.4-4,
      *>    RV-15.51.4-5, RV-15.51.4-6, RV-15.6-T21.45,
      *>    2014-RV-15.6-T22.41, 2002-RV-15.5-T22.35, AR-15.51.3-1,
      *>    AR-15.51.3-2, 2014-AR-15.47.2-1, 2014-AR-15.47.2-2,
      *>    2002-AR-15.40.2-1, 2002-AR-15.40.2-2, AR-15.51.3-3,
      *>    2002-RV-15.40-p2, 2014-RV-15.47-p2, RV-15.51.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.40 LOCALE-COMPARE, with what holds in every locale.
      *> What order one locale gives is that locale's own; g2lc01-
      *> locale-compare shows it for two of WiseOwl COBOL's and is not
      *> portable.
      *> §2002:15.40.3 RV5 - EQ: a value and itself compare "=".
      *> §2002:15.40.2 AR3 - "Arguments may be of different classes":
      *>   NAT-ALN, ALN-NAT and NAT-ALPHA pair a national item with an
      *>   alphanumeric and an alphabetic one of the same letters.
      *>   §2002:15.40.3 RV1 converts the other operand to national,
      *>   so each compares "=".
      *> §2002:15.40.3 RV2 - TRAIL: "trailing spaces are truncated
      *>   from the operands", so ab with three spaces equals ab.
      *>   SPACES: "an operand consisting of all spaces is truncated to
      *>   a single space", so five spaces equal one; ONE-SPACE: they
      *>   do not equal a group of no occurrences, a zero-length item
      *>   (§2002:8.5.4), in a locale where the harness promises that a
      *>   single space does not. LEADING: only trailing spaces are
      *>   truncated, so in that locale ab after a space is not ab.
      *> §2002:15.40.3 RV4 - "Argument-1 and argument-2 are compared
      *>   using the cultural ordering defined by the locale being
      *>   used": the harness promises that L1 and L2 put i and I in
      *>   different orders. ORDER: under one of them i is less, under
      *>   the other it is greater, and with the arguments exchanged
      *>   each answer is the opposite one. Which answer is which is
      *>   RV5's: "<" if argument-1 is less. RELATION: LCOMPREL
      *>   compares the same two letters by a relation condition under
      *>   ALPHABET IS LOCALE, which orders by LC_COLLATE of the
      *>   current locale (§2002:12.2.5.3 GR11, GR12), and the function
      *>   says "<" where the relation is less and ">" where greater.
      *> §2002:15.40.3 RV3 - CURRENT: after SET LOCALE the function
      *>   without a locale-name gives the answer of the locale set,
      *>   and NAMED: with a locale-name that of the locale named. LX
      *>   is a locale that is not available: "the EC-LOCALE-MISSING
      *>   exception condition is set to exist", the declarative runs,
      *>   and RESUME goes on with the next statement.
      *> §2002:15.40.3 RV6 - LEN: the length of the result is 1.
      *> Fails if "<" and ">" change places (RELATION), if an operand
      *> of all spaces is truncated to nothing (ONE-SPACE), or if a
      *> locale-name is ignored (ORDER).
      *> §2023:15.51.4 RV2, RV4, RV5 and RV6 are RV2, RV4, RV5 and
      *> RV6 of 2002 in the same words.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCOMPALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-COLLATE
           LOCALE LX IS SUITE-LOCALE-MISSING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X6     PIC X(6) VALUE "abc".
       01  X3     PIC X(3) VALUE "abc".
       01  A4     PIC A(4) VALUE "abc".
       01  N4     PIC N(4) VALUE N"abc".
       01  SP5    PIC X(5) VALUE SPACES.
       01  N0     PIC 9 VALUE 0.
       01  NOTHING.
           05  T  OCCURS 0 TO 5 DEPENDING ON N0 PIC X.
       01  C      PIC X VALUE "?".
       01  REL    PIC X.
       01  C1     PIC X.
       01  C2     PIC X.
       01  R1     PIC X.
       01  R2     PIC X.
       01  L-E    PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-COMPARE(X3 X3 L1) TO C
           DISPLAY "EQ " C
           MOVE FUNCTION LOCALE-COMPARE(N4 X6 L1) TO C
           DISPLAY "NAT-ALN " C
           MOVE FUNCTION LOCALE-COMPARE(X6 N4 L2) TO C
           DISPLAY "ALN-NAT " C
           MOVE FUNCTION LOCALE-COMPARE(N4 A4 L2) TO C
           DISPLAY "NAT-ALPHA " C
           MOVE FUNCTION LOCALE-COMPARE("ab   " "ab" L1) TO C
           DISPLAY "TRAIL " C
           MOVE FUNCTION LOCALE-COMPARE(SP5 " " L2) TO C
           DISPLAY "SPACES " C
           IF FUNCTION LOCALE-COMPARE(SP5 NOTHING L2) = "="
               DISPLAY "ALL SPACES ARE NOTHING"
           ELSE DISPLAY "ONE-SPACE" END-IF
           IF FUNCTION LOCALE-COMPARE(" ab" "ab" L2) = "="
               DISPLAY "LEADING SPACE DROPPED"
           ELSE DISPLAY "LEADING SPACE KEPT" END-IF
           MOVE FUNCTION LOCALE-COMPARE("i" "I" L1) TO C1
           MOVE FUNCTION LOCALE-COMPARE("i" "I" L2) TO C2
           MOVE FUNCTION LOCALE-COMPARE("I" "i" L1) TO R1
           MOVE FUNCTION LOCALE-COMPARE("I" "i" L2) TO R2
           IF (C1 = "<" AND C2 = ">" AND R1 = ">" AND R2 = "<")
              OR (C1 = ">" AND C2 = "<" AND R1 = "<" AND R2 = ">")
               DISPLAY "ORDER BY THE LOCALE"
           ELSE
               DISPLAY "ORDER WRONG " C1 C2 R1 R2
           END-IF
           SET LOCALE LC_COLLATE TO L1
           MOVE FUNCTION LOCALE-COMPARE("i" "I") TO C
           IF C = C1 DISPLAY "CURRENT L1"
           ELSE DISPLAY "CURRENT WRONG" END-IF
           PERFORM RELATION
           MOVE FUNCTION LOCALE-COMPARE("i" "I" L2) TO C
           IF C = C2 DISPLAY "NAMED L2"
           ELSE DISPLAY "NAMED WRONG" END-IF
           SET LOCALE LC_COLLATE TO L2
           MOVE FUNCTION LOCALE-COMPARE("i" "I") TO C
           IF C = C2 DISPLAY "CURRENT L2"
           ELSE DISPLAY "CURRENT WRONG" END-IF
           PERFORM RELATION
           MOVE FUNCTION LENGTH(FUNCTION LOCALE-COMPARE(X6 X3))
               TO L-E
           DISPLAY "LEN " L-E
           DISPLAY "BEFORE-MISSING"
           MOVE FUNCTION LOCALE-COMPARE(X3 X3 LX) TO C
           DISPLAY "AFTER-MISSING"
           STOP RUN.
       RELATION.
           CALL "LCOMPREL" USING REL C
           IF (C = "<" AND REL = "L") OR (C = ">" AND REL = "G")
               DISPLAY "RELATION THE SAME"
           ELSE
               DISPLAY "RELATION " REL " FUNCTION " C
           END-IF.
       END PROGRAM LCOMPALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCOMPREL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I-SMALL   PIC X VALUE "i".
       01  I-CAPITAL PIC X VALUE "I".
       LINKAGE SECTION.
       01  REL       PIC X.
       01  C         PIC X.
       PROCEDURE DIVISION USING REL C.
       MAIN-P.
           MOVE "E" TO REL
           IF I-SMALL < I-CAPITAL MOVE "L" TO REL END-IF
           IF I-SMALL > I-CAPITAL MOVE "G" TO REL END-IF
           MOVE FUNCTION LOCALE-COMPARE (I-SMALL I-CAPITAL) TO C
           GOBACK.
       END PROGRAM LCOMPREL.

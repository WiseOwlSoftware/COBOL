      *>--- conformance-case
      *> id: locale_comparison_of_alphanumeric_operands
      *> rules: [GR-8.8.4.2.7-p4, GR-8.8.4.2.7-p2, GR-8.8.4.2.7-p6]
      *> accept: {from: 2023}
      *> requires: [A.4.5, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7: in a locale-based comparison "trailing spaces
      *> are truncated from the operands except that an operand
      *> consisting of all spaces is truncated to a single space"
      *> (lines 1 and 2: operands that differ only in trailing spaces
      *> are equal). An alphabetic and an alphanumeric item with the
      *> same letter are equal (line 3); i and I, which the locale puts
      *> in an order (the harness promises it), are not (line 4). The
      *> order of two values is the locale's and is not shown;
      *> LOCALE-COMPARE compares by the same locale with the same
      *> truncation (§2023:15.51.4), so the relation condition agrees
      *> with it (line 5). Z, never written, has the length zero
      *> (§2023:8.5.1.11.3). An item of four
      *> spaces is a single space for the comparison, and the locale
      *> gives a single space another place than no character (line 6).
      *> Fails if trailing spaces count, if the order is not the
      *> locale's, or if an operand of spaces is truncated to nothing:
      *> line 6 is EQUAL. The mapping to national characters is the
      *> implementor's (the row of that sentence is ruled so).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BLOCX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS LS.
       SPECIAL-NAMES.
           ALPHABET LS FOR ALPHANUMERIC IS LOCALE L1
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X6 PIC X(6) VALUE "AB".
       01  X2 PIC X(2) VALUE "AB".
       01  S4 PIC X(4) VALUE SPACES.
       01  S1 PIC X(1) VALUE SPACE.
       01  A5 PIC A(5) VALUE "i".
       01  X7 PIC X(7) VALUE "i".
       01  Z5 PIC X(5) VALUE "I".
       01  Z  PIC X DYNAMIC LENGTH.
       01  R  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X6 = X2 DISPLAY "1 EQUAL"
           ELSE DISPLAY "1 UNEQUAL" END-IF
           IF S4 = S1 DISPLAY "2 EQUAL"
           ELSE DISPLAY "2 UNEQUAL" END-IF
           IF A5 = X7 DISPLAY "3 EQUAL"
           ELSE DISPLAY "3 UNEQUAL" END-IF
           IF A5 = Z5 DISPLAY "4 EQUAL"
           ELSE DISPLAY "4 UNEQUAL" END-IF
           MOVE FUNCTION LOCALE-COMPARE (A5 Z5 L1) TO R
           IF A5 < Z5
               IF R = "<" DISPLAY "5 AS THE FUNCTION"
               ELSE DISPLAY "5 NOT AS THE FUNCTION" END-IF
           ELSE
               IF R = ">" DISPLAY "5 AS THE FUNCTION"
               ELSE DISPLAY "5 NOT AS THE FUNCTION" END-IF
           END-IF
           IF S4 = Z DISPLAY "6 EQUAL"
           ELSE DISPLAY "6 UNEQUAL" END-IF
           STOP RUN.

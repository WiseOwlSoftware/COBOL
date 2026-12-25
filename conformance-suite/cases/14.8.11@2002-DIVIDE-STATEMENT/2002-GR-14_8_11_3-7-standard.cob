      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-7-standard
      *> rules: [2002-GR-14.8.11.3-7, 2014-GR-14.9.11.3-7,
      *>    2014-DOC-A.4.2-1, 2002-SR-14.8.11.2-4]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.11.3 GR7 (DIVIDE statement) under ARITHMETIC IS
      *> STANDARD: "the remainder is the result of the arithmetic
      *> expression (dividend - (subsidiary-quotient * divisor))", and
      *> §2002:14.8.11.3 GR6 c) derives the subsidiary quotient "from
      *> the quotient by truncation of digits at the least significant
      *> end" at identifier-3's digits. The quotient 2 / 3 is "the exact
      *> quotient truncated to 32 significant digits" (§2002:8.8.1.3.5),
      *> .66666666666666666666666666666666. Its move to identifier-3
      *> without ROUNDED rounds it to 31 digits first (§2002:8.8.1.3.1.3
      *> item 3), so Q holds .6666666666666666666666666666667; the
      *> subsidiary quotient is truncated from the 32-digit quotient,
      *> .6666666666666666666666666666666, and the remainder is
      *> 2 - 1.9999999999999999999999999999998 = +.0...02 (31 places).
      *> Why it can fail: a remainder formed from the quotient as
      *> identifier-3 holds it gives 2 - 2.0000000000000000000000000000001
      *> = -.0...01 (kb/Work PB7602). The negative dividend gives the
      *> mirror image, and with ROUNDED the store rounds the 32-digit
      *> quotient itself (§2002:8.8.1.3.1.3) and the remainder is the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVREMST.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q1 PIC SV9(31).
       01 R1 PIC SV9(31).
       01 Q2 PIC SV9(31).
       01 R2 PIC SV9(31).
       01 Q3 PIC SV9(31).
       01 R3 PIC SV9(31).
       01 E  PIC +.9(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE 3 INTO 2 GIVING Q1 REMAINDER R1
           MOVE Q1 TO E
           DISPLAY E
           MOVE R1 TO E
           DISPLAY E
           DIVIDE 3 INTO -2 GIVING Q2 REMAINDER R2
           MOVE Q2 TO E
           DISPLAY E
           MOVE R2 TO E
           DISPLAY E
           DIVIDE 3 INTO 2 GIVING Q3 ROUNDED REMAINDER R3
           MOVE Q3 TO E
           DISPLAY E
           MOVE R3 TO E
           DISPLAY E
           STOP RUN.

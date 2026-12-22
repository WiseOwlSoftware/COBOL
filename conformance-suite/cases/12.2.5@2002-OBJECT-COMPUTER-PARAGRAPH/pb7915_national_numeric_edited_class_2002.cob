      *>--- conformance-case
      *> id: pb7915_national_numeric_edited_class_2002
      *> rules: [2002-GR-12.2.5.3-5, 2002-GR-12.2.5.3-7]
      *> accept: [2002]
      *> requires: [A.4.9, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the locale "tr-TR" and its LC_CTYPE are the
      *> implementor's (§2023:12.3.7.4 GR5, §2002:12.2.6.3 GR5).
      *> kb/Work PB7915. "If locale-name-2 is specified, the initial
      *> national character classification is the character
      *> classification associated with locale-name-2"
      *> (§2023:12.3.6.4 GR5 f), §2002:12.2.5.3 GR5 f)), and it is
      *> used for the UPPER-CASE and LOWER-CASE functions (GR7 a)).
      *> A numeric-edited item of usage national is of class national.
      *> The currency string "Ti" of EN is in it, and UPPER-CASE of
      *> "i" is U+0130 under the Turkish LC_CTYPE, U+0049 ("I") under
      *> the classification of the coded character set, which is the
      *> one in effect for alphanumeric characters here (GR5 e)). UD,
      *> the same picture of usage display, is the control.
      *> COBOL-2002 writes the LOCALE clause before the CURRENCY SIGN
      *> clause and later editions after it (§2002:12.2.6.1,
      *> §2023:12.3.7.2), so the test of 2014 and 2023 is its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7915CLS02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION FOR NATIONAL IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR"
           CURRENCY SIGN IS N"Ti" WITH PICTURE SYMBOL "#"
           CURRENCY SIGN IS "Ti" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EN PIC #9 USAGE NATIONAL.
       01 UD PIC U9.
       01 N3 PIC N(3).
       01 X3 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO EN UD
           MOVE FUNCTION UPPER-CASE (EN) TO N3
           EVALUATE TRUE
             WHEN N3 = N"TI5" DISPLAY "NATIONAL CODED SET"
             WHEN N3 (1:1) = N"T" AND N3 (3:1) = N"5"
               AND FUNCTION ORD (N3 (2:1)) = 305
               DISPLAY "NATIONAL LOCALE"
             WHEN OTHER DISPLAY "NATIONAL OTHER"
           END-EVALUATE
           MOVE FUNCTION UPPER-CASE (UD) TO X3
           DISPLAY "DISPLAY " X3
           STOP RUN.

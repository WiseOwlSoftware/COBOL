      *>--- conformance-case
      *> id: class_range_is_in_the_native_order
      *> rules: [GR-12.3.7.4-12, 2014-GR-12.3.6.3-12,
      *>    2002-GR-12.2.6.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR12 (§2014:12.3.6.3 GR12, §2002:12.2.6.3
      *> GR12): "If the THROUGH phrase is specified, the contiguous
      *> characters in the native character set beginning with the
      *> character specified by the value of literal-5, and ending with
      *> the character specified by the value of literal-6, are
      *> included". The program collating sequence AL has A, C and B in
      *> this order. K1 is "A" THRU "C" and K2 the same IN AL: in the
      *> native set B stands between A and C, so it belongs to both. In
      *> the order of AL it stands behind C. AZ has the two characters
      *> A and Z. K3 is 1 THRU 2 IN AZ, that is from the character A to
      *> the character Z of the native set, and M is between them. A
      *> lower-case letter is in none of the ranges. Fails if a range
      *> is taken from the order of the program collating sequence, or
      *> of the alphabet of the IN phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNATO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "A" "C" "B"
           ALPHABET AZ IS "A" "Z"
           CLASS K1 IS "A" THRU "C"
           CLASS K2 IS "A" THRU "C" IN AL
           CLASS K3 IS 1 THRU 2 IN AZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-B PIC X VALUE "B".
       01  ITEM-M PIC X VALUE "M".
       01  ITEM-L PIC X VALUE "b".
       PROCEDURE DIVISION.
       MAIN-P.
           IF ITEM-B IS K1 DISPLAY "K1 HAS B"
               ELSE DISPLAY "K1 LACKS B" END-IF
           IF ITEM-B IS K2 DISPLAY "K2 HAS B"
               ELSE DISPLAY "K2 LACKS B" END-IF
           IF ITEM-M IS K3 DISPLAY "K3 HAS M"
               ELSE DISPLAY "K3 LACKS M" END-IF
           IF ITEM-L IS K1 OR ITEM-L IS K2 OR ITEM-L IS K3
               DISPLAY "A RANGE HAS A LOWER-CASE LETTER"
               ELSE DISPLAY "NO LOWER-CASE LETTER" END-IF
           STOP RUN.

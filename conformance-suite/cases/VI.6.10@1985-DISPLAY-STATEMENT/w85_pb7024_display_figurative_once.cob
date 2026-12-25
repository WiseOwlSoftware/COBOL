      *>--- conformance-case
      *> id: w85_pb7024_display_figurative_once
      *> rules: [1985-GR-VI.6.10.4-3, 1985-GR-VI.6.10.4-7,
      *>    2002-GR-14.8.10.3-7]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of DISPLAY's figurative
      *> constant rule and of its default device.
      *> §1985:VI.6.10.4 GR3 - "If a figurative constant is specified
      *> as one of the operands, only a single occurrence of the
      *> figurative constant is displayed." Each line brackets its
      *> operands, so a repeated or missing occurrence changes it:
      *>   1  ALL "AB" -> AB, once.
      *>   2  ALL "XYZ" and ALL "Q" -> XYZ and Q, once each.
      *>   3  SPACE -> one space; SPACES, the same constant, likewise.
      *>   4  QUOTE and QUOTES -> one quotation mark each.
      *>   5  ZERO and ZEROS -> one 0 each.
      *>   6  the contrast: ALL "AB" given a size by an item's VALUE
      *>      clause fills its six positions, ABABAB, so line 1's
      *>      single occurrence is DISPLAY's rule.
      *> Only alphanumeric operands are displayed; the device form of
      *> no numeric item is read.
      *> §1985:VI.6.10.4 GR7 - no DISPLAY has an UPON phrase, so each
      *> goes to the implementor's standard display device: the device
      *> whose lines the suite compares, in the order displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85DSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC X(6) VALUE ALL "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "1[" ALL "AB" "]".
           DISPLAY "2[" ALL "XYZ" "][" ALL "Q" "]".
           DISPLAY "3[" SPACE "][" SPACES "]".
           DISPLAY "4[" QUOTE "][" QUOTES "]".
           DISPLAY "5[" ZERO "][" ZEROS "]".
           DISPLAY "6[" F "]".
           STOP RUN.

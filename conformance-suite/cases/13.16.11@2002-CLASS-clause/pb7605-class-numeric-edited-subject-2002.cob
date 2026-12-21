      *>--- conformance-case
      *> id: pb7605-class-numeric-edited-subject-2002
      *> rules: [2002-SR-13.16.11.2-1, 2002-GR-13.16.11.3-3]
      *> accept: [2002]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2002 13.16.11.2 SR1 (the twin from 2014 is
      *> conformance:cases/13.18.11-CLASS/pb7605-class-numeric-edited-subject):
      *> "The subject of the entry shall be of class alphabetic,
      *> alphanumeric, or national." §2002:8.5.2 Table 3 (§2023:8.5.2.1
      *> Table 2) puts category numeric-edited in class alphanumeric when
      *> its usage is display and in class national when its usage is
      *> national, so a CLASS clause on a numeric-edited item is legal;
      *> a compiler that refuses it fails the test. GR3: "The operand of
      *> the CLASS clause is used to check each character of the value of
      *> the data item", so the test reads the characters the editing
      *> wrote, spaces included; the class condition's syntax rules on
      *> category numeric-edited (§2002:8.8.4.1.3.2 SR5) restrict a class
      *> condition the program writes, not this check.
      *>   NE1 PIC ZZ9 CLASS NUMERIC, NE2 PIC ZZ9 CLASS DIGSP ("0" THRU
      *>   "9" and space), NE3 PIC ZZ9 USAGE NATIONAL CLASS NUMERIC, NE4
      *>   PIC ZZZ CLASS ALPHABETIC.
      *> Every value is valid on format (each is what a MOVE of a number
      *> to the item writes), so the CLASS clause takes effect (GR2).
      *>  1 "123" in NE1-NE3 and "   " (zero, all suppressed) in NE4:
      *>    every character is a digit, a DIGSP character, or a space
      *>    (ALPHABETIC admits space, §2002:8.8.4.1.3.3 GR2b): none invalid.
      *>  2 " 12" in all four: a space is no digit (NE1, NE3 invalid on
      *>    content), is a DIGSP character (NE2 valid), and "1" is no
      *>    letter (NE4 invalid on content).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7605N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DIGSP IS "0" THRU "9" " ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 NE1 PIC ZZ9 CLASS IS NUMERIC.
          05 NE2 PIC ZZ9 CLASS IS DIGSP.
          05 NE3 PIC ZZ9 USAGE NATIONAL CLASS IS NUMERIC.
          05 NE4 PIC ZZZ CLASS IS ALPHABETIC.
       01 S.
          05 S1 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR NE1.
          05 S2 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR NE2.
          05 S3 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR NE3.
          05 S4 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR NE4.
       PROCEDURE DIVISION.
           MOVE 123 TO NE1 NE2 NE3
           MOVE 0 TO NE4
           MOVE ALL "-" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           MOVE 12 TO NE1 NE2 NE3 NE4
           MOVE ALL "-" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           STOP RUN.

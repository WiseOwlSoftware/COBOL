*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb422-all-multichar-compare-numeric
*> rules: [SR-8.3.3.6.3-3]
*> portable: unverified
*>---
*> ISO 1989:2023 8.3.3.6.3 SR3: "If the length of literal-1 is greater than one, it is not permitted to be
*> associated with a numeric or numeric-edited item." 8.3.3.6.4 GR2's NOTE 1: "A figurative constant is
*> associated with a data item or literal when, for example, the figurative constant is moved to it, compared
*> with it, or paired with it in a binary operation."
*> kb/Work PB422: the COMPARISON arm of the association was screened at no edition (the MOVE arm rode SR5's
*> 2023 row); a numeric-EDITED item is asked the same. Edge DERIVED (VCR Table 7 row 7.13): an obsolete
*> ANSI-85 element deleted by ISO 2002 - the 85 positive twin is 85/pb422_all_multichar_numeric_85.
*> COBOL0902, from the one relation checkpoint (IF / EVALUATE / PERFORM UNTIL / SEARCH WHEN).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB422NCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NED PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 575 TO NED
           IF NED = ALL "57"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STOP RUN.
*>--- test
*> id: pb422-all-multichar-move-numeric
*> rules: [SR-8.3.3.6.3-3]
*> portable: unverified
*>---
*> ISO 1989:2023 8.3.3.6.3 SR3: "If the length of literal-1 is greater than one, it is not permitted to be
*> associated with a numeric or numeric-edited item." 8.3.3.6.4 GR2's NOTE 1 makes a MOVE an association.
*> kb/Work PB422: this is NOT 14.9.25.3 SR5 - SR5's digit-only exception has no length qualifier, so ALL "57"
*> is inside what SR5 permits and only SR3 bars it. It rode SR5's 2023 removal row, which accepted it silently
*> at 2002/2014 and at 2023 named the wrong rule. Edge DERIVED (VCR Table 7 row 7.13): an obsolete ANSI-85
*> element deleted by ISO 2002 - the 85 positive twin is 85/pb422_all_multichar_numeric_85. COBOL0902.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB422NMV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION.
           MOVE ALL "57" TO N
           DISPLAY "N=[" N "]"
           STOP RUN.
*>--- test
*> id: pb110_symbolic_and_class_in
*> rules: [SR-8.3.3.6.3-4, GR-8.3.3.6.4-2, GR-8.3.3.6.4-3, SR-12.3.7.3-16, SR-12.3.7.3-17, GR-12.3.7.4-7, GR-12.3.7.4-11, GR-12.3.7.4-12]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO 12.3.7 SYMBOLIC CHARACTERS and CLASS ... IN alphabet-name (kb/Work PB110 - the clause was accepted-inert
      *> and the IN phrase of CLASS was silently ignored, building the class from NATIVE ordinals - a wrong answer).
      *> 12.3.7.4 GR11: symbolic-character-1 defines a FIGURATIVE CONSTANT whose value is the character at ordinal
      *> integer-1 in the native character set (b) or in the coded character set of the IN alphabet (GR11 b's "if the
      *> IN phrase is specified"); 8.3.3.6.2 Format 7 [ALL] symbolic-character-1; 8.3.3.6.4 GR2 the figurative fill,
      *> GR3 b one character in an unsized context. GR12 a: a numeric CLASS literal under IN is the ordinal within
      *> alphabet-name-4's character set - for REV ("Z" THRU "A") ordinal 1 is "Z", so BYORD = ordinals 1-3 = Z,Y,X.
      *>
      *> What each line proves:
      *>   VAL-ESC   - VALUE ESC: ordinal 28 of the native set = char 27 (ORD 28); the VALUE-clause figurative fill.
      *>   VAL-FILL3 - VALUE BELL on PIC X(3): position 3 also holds the character (GR2's repetition).
      *>   MOVE-FILL - MOVE BELL TO X(4): the receiver fills (GR2).
      *>   ALL-ZED   - MOVE ALL ZED (ZED IS 1 IN REV = "Z"): the explicit-ALL Format 7 fills with Z (ORD 91).
      *>   STRING-SC - STRING with a symbolic operand: ONE character (GR3 b).
      *>   BYORD-ZYX / BYORD-ABC - CLASS BYORD IS 1 THRU 3 IN REV: "ZYX" IS in the class, "ABC" is NOT (the native
      *>               ordinals 1-3 would be NUL/SOH/STX - the old wrong answer made neither true; a class from REV's
      *>               ordinals makes exactly one true).
      *>   EQ-ESC    - a relation against the figurative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110SYM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS BYORD IS 1 THRU 3 IN REV
           ALPHABET REV IS "Z" THRU "A"
           SYMBOLIC CHARACTERS ESC BELL ARE 28 8
           SYMBOLIC CHARACTERS ZED IS 1 IN REV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y               PIC X VALUE ESC.
       01  F3              PIC X(3) VALUE BELL.
       01  ZYX             PIC X(3) VALUE "ZYX".
       01  ABC             PIC X(3) VALUE "ABC".
       01  S               PIC X(4).
       01  N               PIC 9(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD(Y) TO N
           DISPLAY "VAL-ESC=" N
           MOVE FUNCTION ORD(F3(3:1)) TO N
           DISPLAY "VAL-FILL3=" N
           MOVE BELL TO S
           MOVE FUNCTION ORD(S(4:1)) TO N
           DISPLAY "MOVE-FILL=" N
           MOVE ALL ZED TO S
           MOVE FUNCTION ORD(S(2:1)) TO N
           DISPLAY "ALL-ZED=" N
           MOVE SPACES TO S
           STRING "A" ZED DELIMITED BY SIZE INTO S
           MOVE FUNCTION ORD(S(2:1)) TO N
           DISPLAY "STRING-SC=" N
           IF ZYX IS BYORD DISPLAY "BYORD-ZYX=yes" ELSE DISPLAY "BYORD-ZYX=no" END-IF
           IF ABC IS BYORD DISPLAY "BYORD-ABC=yes" ELSE DISPLAY "BYORD-ABC=no" END-IF
           IF Y = ESC DISPLAY "EQ-ESC=yes" ELSE DISPLAY "EQ-ESC=no" END-IF
           GOBACK.
END PROGRAM PB110SYM.

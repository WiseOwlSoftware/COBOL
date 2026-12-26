*>--- conformance-case
*> id: suite14_class_clause_for_phrase
*> rules: [SR-12.3.7.3-17, GR-12.3.7.4-12, 2002-SR-12.2.6.2-17,
*>    2002-GR-12.2.6.3-12, 2014-GR-12.3.6.3-12, 2014-SR-12.3.6.2-17,
*>    2014-FMT-12.3.6.1, FMT-12.3.7.2, 2002-SR-12.2.6.2-11,
*>    SR-12.3.7.3-11]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The CLASS clause with the FOR phrase (§2014:12.3.6.3 GR12,
      *> §2023:12.3.7.4 GR12): the literals define the exclusive set of
      *> characters of the class.
      *> ORD-A: a numeric literal is an ordinal of the character set of
      *> the IN phrase; characters 66 to 68 of STANDARD-1 are A, B and C.
      *> ORD-N: the national alphabet KL has K and L at the ordinals 1
      *> and 2.
      *> SPACE is the space character, and ALL "AB" has the length of its
      *> literal, so its members are A and B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CLFP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 FOR ALPHANUMERIC IS STANDARD-1
           ALPHABET KL FOR NATIONAL IS N"K" N"L"
           CLASS HEX-N FOR NATIONAL IS N"0" THRU N"9" N"A" THRU N"F"
           CLASS ORD-A FOR ALPHANUMERIC IS 66 THRU 68 IN STD1
           CLASS ORD-N FOR NATIONAL IS 1 THRU 2 IN KL
           CLASS SPC IS SPACE "X"
           CLASS ALLAB IS ALL "AB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NH PIC N(3) VALUE N"1F9".
       01 NG PIC N(2) VALUE N"1G".
       01 A1 PIC X(3) VALUE "CAB".
       01 A2 PIC X(3) VALUE "CAD".
       01 G1 PIC N(2) VALUE N"LK".
       01 G2 PIC N(2) VALUE N"AK".
       01 S1 PIC X(3) VALUE "X X".
       01 S2 PIC X(3) VALUE "XYX".
       01 L1 PIC X(4) VALUE "ABBA".
       01 L2 PIC X(4) VALUE "ABC ".
       PROCEDURE DIVISION.
       MAIN.
           IF NH IS HEX-N DISPLAY "NH-HEXN=YES" ELSE DISPLAY "NH-HEXN=NO" END-IF
           IF NG IS HEX-N DISPLAY "NG-HEXN=YES" ELSE DISPLAY "NG-HEXN=NO" END-IF
           IF A1 IS ORD-A DISPLAY "A1-ORDA=YES" ELSE DISPLAY "A1-ORDA=NO" END-IF
           IF A2 IS ORD-A DISPLAY "A2-ORDA=YES" ELSE DISPLAY "A2-ORDA=NO" END-IF
           IF G1 IS ORD-N DISPLAY "G1-ORDN=YES" ELSE DISPLAY "G1-ORDN=NO" END-IF
           IF G2 IS ORD-N DISPLAY "G2-ORDN=YES" ELSE DISPLAY "G2-ORDN=NO" END-IF
           IF S1 IS SPC DISPLAY "S1-SPC=YES" ELSE DISPLAY "S1-SPC=NO" END-IF
           IF S2 IS SPC DISPLAY "S2-SPC=YES" ELSE DISPLAY "S2-SPC=NO" END-IF
           IF L1 IS ALLAB DISPLAY "L1-ALLAB=YES" ELSE DISPLAY "L1-ALLAB=NO" END-IF
           IF L2 IS ALLAB DISPLAY "L2-ALLAB=YES" ELSE DISPLAY "L2-ALLAB=NO" END-IF
           STOP RUN.

*>--- conformance-case
*> id: pb148_display_forms
*> rules: [GR-14.9.11.4-1, GR-14.9.11.4-6, DOC-A.1-56, 2014-DOC-A.1-48,
*>    2014-GR-14.9.10.3-1, 2014-GR-14.9.10.3-4, 2014-GR-14.9.10.3-6]
*> accept: [2002, 2014]
*> requires: [2002-B.3-5, 2014-A.3-16]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB148DF.
      *> kb/Work PB148 - §2002:14.8.10.3 GR3: "If a figurative constant
      *> is specified as one of the operands, only a single occurrence of
      *> the figurative constant is displayed" - ALL literal-1 displays a
      *> SINGLE occurrence of the literal (alphanumeric, hex and boolean
      *> spellings); a boolean DISPLAY item shows its '0'/'1' characters.
      *> The conversion of any other item to the device is the
      *> implementor's (§2002:14.8.10.3 GR1), so the signed binary items
      *> and the FLOAT-LONG item are moved to numeric-edited items first:
      *> PIC +9(4) gives -0123 and +0123, PIC 9.9 gives 1.5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SC PIC S9(4) COMP VALUE -123.
       01 SP2 PIC S9(4) COMP VALUE 123.
       01 FL USAGE FLOAT-LONG VALUE 1.5.
       01 BL PIC 1(3) VALUE B"101".
       01 E1 PIC +9(4).
       01 E2 PIC +9(4).
       01 EF PIC 9.9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" ALL "AB" "]"
           DISPLAY "[" ALL X"43" "]"
           DISPLAY "[" ALL B"101" "]"
           MOVE SC TO E1
           MOVE SP2 TO E2
           DISPLAY "[" E1 "]" E2 "]"
           MOVE FL TO EF
           DISPLAY "[" EF "]"
           DISPLAY "[" BL "]"
           STOP RUN.

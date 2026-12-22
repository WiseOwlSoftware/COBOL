      *>--- conformance-case
      *> id: pb7235-group-class-numeric-subordinate
      *> rules: [GR-13.18.11.4-2, GR-13.18.11.4-3, GR-13.18.11.4-4,
      *>    2014-GR-13.18.11.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.11.4 GR4: "If the subject of the entry is an
      *> alphanumeric group item or national group item, General rules 2
      *> and 3 are applied to each of its subordinate elementary items".
      *> GR3: "The operand of the CLASS clause is used to check each
      *> character of the value of the data item as described in 8.8.4.4,
      *> Simple class condition." A subordinate numeric item of usage
      *> display has characters, so its digits are checked as characters
      *> against the group's class; GR2: only when the item is still valid
      *> on format. §2023:8.8.4.4.3 SR4 restricts a class condition the
      *> program writes, not this check.
      *>   G1 CLASS ALPHABETIC over G1-X PIC X, G1-N PIC 99
      *>   G2 CLASS LETTERDIGIT over G2-N PIC 99, G2-E PIC Z9
      *>   G3 CLASS ALPHABETIC over G3-B PIC 1(2) USAGE DISPLAY
      *> Expected, case by case:
      *>  1 G1-N "12": valid on format; "1" and "2" are not letters or
      *>    space (§2023:8.8.4.4.4 GR3 b): CONTENT.
      *>  2 G1-N "1x": invalid on format, so no content check (GR2):
      *>    FORMAT only.
      *>  3 G2-N "12", G2-E " 7": every character is in LETTERDIGIT (a
      *>    space is one of its characters): nothing raised.
      *>  4 G2-E "-7": "-" is no LETTERDIGIT character, but Z9 does not
      *>    admit it, so FORMAT only (GR2).
      *>  5 G3-B "10": a boolean item of usage display, valid on format;
      *>    "1" and "0" are not letters or space: CONTENT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235GC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS LETTERDIGIT IS "0" THRU "9" "A" THRU "Z" " ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G1        CLASS IS ALPHABETIC.
               10  G1-X  PIC X.
               10  G1-N  PIC 99.
           05  G2        CLASS IS LETTERDIGIT.
               10  G2-N  PIC 99.
               10  G2-E  PIC Z9.
           05  G3        CLASS IS ALPHABETIC.
               10  G3-B  PIC 1(2) USAGE DISPLAY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 G1-N digits"
           MOVE "A1212 710" TO REC
           VALIDATE G1
           DISPLAY "2 G1-N not numeric"
           MOVE "A1x12 710" TO REC
           VALIDATE G1
           DISPLAY "3 G2 valid"
           MOVE "A1212 710" TO REC
           VALIDATE G2
           DISPLAY "4 G2-E not edited"
           MOVE "A1212-710" TO REC
           VALIDATE G2
           DISPLAY "5 G3-B boolean"
           VALIDATE G3
           DISPLAY "done"
           STOP RUN.

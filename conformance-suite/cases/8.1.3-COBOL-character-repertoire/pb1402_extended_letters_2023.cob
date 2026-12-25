*>--- conformance-case
*> id: pb1402_extended_letters_2023
*> rules: [GR-8.1.3.2-3, GR-8.1.3.2-4, DOC-A.1-20, GR-8.1.1-p3,
*>    GR-8.1.2-p7, DOC-A.4.6-1, GR-8.1.3.1-p2, GR-C.2-p1, SR-B.1-p2, SR-8.3.2.1-p1,
*>    SR-8.3.2.2-p5, GR-8.1.3.2-1]
*> accept: {from: 2023}
*> requires: [A.4.6]
*> source-format: free
*>---
      *> kb/Work PB1402 - the COBOL 2023 Annex B and Annex C (ISO 8.1.3.2 GR4; 8.3.2.1). U+0131 and
      *> U+03C2 no longer fold (Annex E.2 item 14), so each names a word of its own; E.3.3 items 5 and 6
      *> add the capital sharp s, Adlam and the combining marks; E.3.3 item 4 lets the Kelvin sign start
      *> a word; U+30FB is medial only (E.2 item 4). The Kelvin sign pairs with the BASIC letter k, (212A,006B), which
      *> 8.1.3.2 4) b) does not reach (kb/Work PB4420): K-WERT is a word of its own, written with the Kelvin sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402XM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ıTEM            PIC X    VALUE "D".
       01 ITEM            PIC X    VALUE "I".
       01 Xς              PIC X    VALUE "F".
       01 XΣ              PIC X    VALUE "S".
       01 GRÖẞE           PIC X(3) VALUE "BIG".
       01 𞤀𞤁            PIC X    VALUE "A".
       01 CAFÉ           PIC X    VALUE "C".
       01 K-WERT          PIC X    VALUE "K".
       01 A・B            PIC X    VALUE "M".
       PROCEDURE DIVISION.
       ANFANG.
           IF ıtem = "D" AND item = "I" DISPLAY "DI" END-IF.
           IF xς = "F" AND xσ = "S" DISPLAY "FS" END-IF.
           IF größe = "BIG" DISPLAY "BIG" END-IF.
           IF 𞤢𞤣 = "A" DISPLAY "A" END-IF.
           IF café = "C" DISPLAY "C" END-IF.
           IF K-wert = "K" DISPLAY "K" END-IF.
           IF a・b = "M" DISPLAY "M" END-IF.
           STOP RUN.
       END PROGRAM PB1402XM.

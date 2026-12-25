*>--- conformance-case
*> id: pb1284-renames-bit-area-fractional
*> rules: [SR-13.18.45.3-10, 2014-SR-13.18.45.2-10,
*>    2002-SR-13.16.43.2-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1284-renames-bit-area-fractional-ok
*> source-format: free
*>---
      *> §2023:13.18.45.3 SR10: "The area described by data-name-2 THROUGH
      *> data-name-3 shall define an integral number of bytes."
      *> (§2002:13.16.43.2 SR9 and §2014:13.18.45.2 SR10 say the same.)
      *> The range A THRU B describes five bits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284RB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC 1(3) USAGE BIT VALUE B"101".
          05 B PIC 1(2) USAGE BIT VALUE B"11".
          05 C PIC 1(3) USAGE BIT VALUE B"000".
       66 X2 RENAMES A THRU B. *> <<
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.

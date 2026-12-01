*>--- conformance-case
*> id: pb6467-floating-literal-exponent-past-int
*> rules: [SR-8.3.3.3.3-3]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 1989:2023 8.3.3.3.3 SR3: the exponent "shall have a maximum of four digits" (three at COBOL-2002,
      *> 2002:8.3.1.2.2.2 item 3). Each VALUE below carries an exponent far past that limit, eleven or ten digits,
      *> and each is COBOL1661, the one verdict. The legs fail when the binder goes on to read the refused literal:
      *> a fixed-point subject (X, Z) has its floating-point VALUE rewritten to the exact fixed-point value
      *> (8.3.3.3.3 GR5), and a floating-point numeric-edited subject (Y) and a level-88 (X-BIG) have the
      *> literal's digit span measured against the PICTURE (13.18.63.3 SR2, SR6). An eleven-digit exponent
      *> passes the int range and threw OverflowException from the expansion and the measure, an internal
      *> compiler error; the ten-digit one asked the expansion for two thousand million zeros (kb/Work PB6467).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6467XP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(5) VALUE 1.5E99999999999.
          88 X-BIG VALUE 2.5E99999999999.
       01 Y PIC +9.99E+99 VALUE 1.5E99999999999.
       01 Z PIC 9(5) VALUE 1.5E2000000000.
       PROCEDURE DIVISION.
           DISPLAY X Y Z
           STOP RUN.

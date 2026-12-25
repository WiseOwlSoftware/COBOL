      *>--- conformance-case
      *> id: suite14_symbols_of_national_and_display_items
      *> rules: [GR-13.18.40.4-1, 2002-GR-13.16.38.3-1,
      *>    2014-GR-13.18.40.3-1, 2014-GR-13.18.40.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR1: "When the usage of the subject of the
      *> entry is national, each symbol representing a character
      *> position defines a national character position. When the
      *> usage of the subject of the entry is display, each symbol
      *> representing a character position defines an alphanumeric
      *> character position."
      *> A national item of four symbols has four national positions,
      *> and its bytes are four times those of one national character;
      *> the national number and the national edited number likewise.
      *> The display items have as many alphanumeric positions as
      *> symbols.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PICNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N VALUE N"Z".
       01 N4 PIC N(4) VALUE N"ABCD".
       01 NN PIC 9(3) USAGE NATIONAL VALUE 7.
       01 NE PIC ZZ9.9 USAGE NATIONAL.
       01 X1 PIC X VALUE "Z".
       01 X4 PIC X(4) VALUE "ABCD".
       01 XE PIC ZZ9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH (N4) = 4 AND FUNCTION BYTE-LENGTH (N4)
               = 4 * FUNCTION BYTE-LENGTH (N1)
               DISPLAY "N(4) 4 NATIONAL POSITIONS"
           ELSE DISPLAY "N(4) DIFFERS" END-IF
           IF N4 (2:2) = N"BC" DISPLAY "POSITIONS 2 AND 3 ARE BC"
           ELSE DISPLAY "POSITIONS 2 AND 3 DIFFER" END-IF
           IF FUNCTION LENGTH (NN) = 3 AND FUNCTION BYTE-LENGTH (NN)
               = 3 * FUNCTION BYTE-LENGTH (N1)
               DISPLAY "9(3) 3 NATIONAL POSITIONS"
           ELSE DISPLAY "9(3) DIFFERS" END-IF
           IF FUNCTION LENGTH (NE) = 5 AND FUNCTION BYTE-LENGTH (NE)
               = 5 * FUNCTION BYTE-LENGTH (N1)
               DISPLAY "ZZ9.9 5 NATIONAL POSITIONS"
           ELSE DISPLAY "NATIONAL ZZ9.9 DIFFERS" END-IF
           IF FUNCTION LENGTH (X4) = 4 AND FUNCTION BYTE-LENGTH (X4)
               = 4 * FUNCTION BYTE-LENGTH (X1)
               DISPLAY "X(4) 4 ALPHANUMERIC POSITIONS"
           ELSE DISPLAY "X(4) DIFFERS" END-IF
           IF FUNCTION LENGTH (XE) = 5 AND FUNCTION BYTE-LENGTH (XE)
               = 5 * FUNCTION BYTE-LENGTH (X1)
               DISPLAY "ZZ9.9 5 ALPHANUMERIC POSITIONS"
           ELSE DISPLAY "DISPLAY ZZ9.9 DIFFERS" END-IF
           STOP RUN.

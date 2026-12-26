      *>--- conformance-case
      *> id: national_literal_hexadecimal_format
      *> rules: [2002-FMT-8.3.1.2.4.1, 2014-FMT-8.3.1.2.4.1,
      *>    2014-SR-8.3.1.2-p3, 2002-GR-8.1.2.1-3, 2014-GR-8.1.2.1-3,
      *>    GR-8.1.3.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.1, format 2: NX"..." and NX'...'.
      *> §2014:8.3.1.2: the hexadecimal digits are the digits 0 through
      *> 9 and the letters A through F, for hexadecimal-national
      *> literals too. How many digits make one national character and
      *> which character they are is the implementor's; the 48 digits
      *> are whole characters for 2, 4 or 8 digits a character, and only
      *> the letter in the last place differs.
      *> The same digits give the same characters in either quotation
      *> symbol and in small letters; another last digit gives another
      *> character, so the digits A through F are read.
      *> Fails if one of the forms is refused, or if a digit is ignored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXFORMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(24).
       01 B PIC N(24).
       01 C PIC N(24).
       01 D PIC N(24).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE NX"00000041000000410000004100000041000000410000004A"
               TO A
           MOVE NX'00000041000000410000004100000041000000410000004A'
               TO B
           MOVE NX"00000041000000410000004100000041000000410000004a"
               TO C
           MOVE NX"00000041000000410000004100000041000000410000004F"
               TO D
           IF A = B DISPLAY "BOTH SYMBOLS"
           ELSE DISPLAY "THE SYMBOLS DIFFER" END-IF
           IF A = C DISPLAY "SMALL LETTERS"
           ELSE DISPLAY "SMALL LETTERS DIFFER" END-IF
           IF A = D DISPLAY "A IS F"
           ELSE DISPLAY "A AND F" END-IF
           IF A = SPACES DISPLAY "NOTHING"
           ELSE DISPLAY "CHARACTERS" END-IF
           STOP RUN.

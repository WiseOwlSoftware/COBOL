      *>--- conformance-case
      *> id: picture_validated_zero_minus_and_fraction
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14,
      *>    GR-13.18.40.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR15 (§2002:13.16.38.3 GR14, §2014:13.18.40.3
      *> GR14), the content a VALIDATE statement checks for the symbols
      *> 0, -, S and Z.
      *> The symbol 0 is "a character position that will be checked to
      *> contain the character zero": 102 is good in F-A, 112 is bad. The
      *> symbol - as a fixed insertion symbol is checked for a sign of
      *> Table 8, a space or the character -: -12 is good in F-B, +12 is
      *> bad. S with a SEPARATE sign: the character + or -: -12 is good
      *> in F-C, ?12 is bad; the sign of F-F trails, so 12- and 12+ are
      *> good there and -12 is bad. Z "at the rightmost digit position after the
      *> decimal point position" is a space only if the content of the
      *> item is zero: two spaces are good in F-D, 1 and a space are bad.
      *> A value that is not negative has a space for the - of F-B and two
      *> spaces for the CR of F-E (Table 8): both are good in the second
      *> record; CX is bad.
      *> The second record: G-S has S without a SIGN clause and holds
      *> what MOVE -12 stored, and a position of the symbol 9 is
      *> checked "with the possible inclusion of an operational sign",
      *> so the value is good; G-A is AAA with A, a space and b, which
      *> the ALPHABETIC class condition calls alphabetic: good.
      *> Fails if one of the symbols is not checked (a good letter in the
      *> third line), if the first position of F-F is checked for the
      *> sign, or if one refuses what it permits (E in the first).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICVZMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  F-A   PIC 909.
           05  F-B   PIC -99.
           05  F-C   PIC S99 SIGN LEADING SEPARATE.
           05  F-D   PIC ZVZ.
           05  F-E   PIC 99CR.
           05  F-F   PIC S99 SIGN TRAILING SEPARATE.
       01  REC-X REDEFINES REC PIC X(18).
       01  REC2.
           05  G-S   PIC S99.
           05  G-A   PIC AAA.
       01  ST2.
           05  S-S PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR G-S
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR G-S.
           05  S-G PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR G-A
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR G-A.
       01  ST.
           05  S-A PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-A
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-A.
           05  S-B PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-B
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-B.
           05  S-C PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-C
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-C.
           05  S-D PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-D
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-D.
           05  S-E PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-E
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-E.
           05  S-F PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-F
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-F.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "?" TO ST
           MOVE "102-12-12  12CR12-" TO REC-X
           VALIDATE REC
           DISPLAY "GOOD " ST
           MOVE ALL "?" TO ST
           MOVE "102 12+12  12  12+" TO REC-X
           VALIDATE REC
           DISPLAY "GOOD " ST
           MOVE ALL "?" TO ST
           MOVE "112+12?121 12CX-12" TO REC-X
           VALIDATE REC
           DISPLAY "BAD  " ST
           MOVE ALL "?" TO ST2
           MOVE -12 TO G-S
           MOVE "A b" TO G-A
           VALIDATE REC2
           DISPLAY "SIGN AND SPACE " ST2
           STOP RUN.

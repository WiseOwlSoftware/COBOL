      *>--- conformance-case
      *> id: edited_zero_with_each_suppression_and_floating_symbol
      *> rules: [GR-13.18.40.5-7, 2014-GR-13.18.40.4-7,
      *>    2002-GR-13.16.38.4-7, 1985-GR-VI.5.9.5-8, GR-13.18.40.5-6,
      *>    2014-GR-13.18.40.4-6, 2002-GR-13.16.38.4-6,
      *>    1985-GR-VI.5.9.5-7, 2002-GR-13.16.38.3-12,
      *>    SR-13.18.40.3-27,
      *>    1985-GR-VI.5.9.5-3, 2014-GR-13.18.40.3-12]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 GR7 b), all numeric character positions
      *> represented by the zero-suppression symbol: "If the value is
      *> zero and the zero-suppression symbol is the symbol 'Z', all
      *> character positions of the item will contain the character
      *> space." So the period, the comma, the slant, a 0, a sign and a
      *> currency symbol are spaces too (Z01 to Z07). With the symbol *,
      *> "all character positions of the item will contain the character
      *> asterisk, but the decimal separator, when specified, will appear
      *> in the item" (Z08 to Z11).
      *> GR6 b): floating symbols in all numeric character positions and
      *> the value zero: all spaces (Z12 to Z15).
      *> GR7 a), Z or * left of the point only: the suppression ends at
      *> the point (Z16, Z17).
      *> The same rules: §2014:13.18.40.4 GR6 and GR7, §2002:13.16.38.4
      *> GR6 and GR7, §1985:VI.5.9.5 rules 7 and 8.
      *> Fails if the point or another editing character of an item that
      *> is to be all spaces is shown, or if the point is lost among
      *> asterisks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDZEACH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z01 PIC ZZ.ZZ.
       01  Z02 PIC Z,ZZZ.ZZ.
       01  Z03 PIC Z,ZZZ.
       01  Z04 PIC Z/ZZ.ZZ.
       01  Z05 PIC ZBZ0Z.ZZ.
       01  Z06 PIC +ZZ.ZZ.
       01  Z07 PIC $ZZ.ZZCR.
       01  Z08 PIC **.**.
       01  Z09 PIC *,***.**.
       01  Z10 PIC *,***.
       01  Z11 PIC $**.**DB.
       01  Z12 PIC $$.$$.
       01  Z13 PIC $,$$$.$$.
       01  Z14 PIC --.--.
       01  Z15 PIC +,+++.++.
       01  Z16 PIC ZZ.99.
       01  Z17 PIC **.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO Z01. DISPLAY "[" Z01 "]".
           MOVE 0 TO Z02. DISPLAY "[" Z02 "]".
           MOVE 0 TO Z03. DISPLAY "[" Z03 "]".
           MOVE 0 TO Z04. DISPLAY "[" Z04 "]".
           MOVE 0 TO Z05. DISPLAY "[" Z05 "]".
           MOVE 0 TO Z06. DISPLAY "[" Z06 "]".
           MOVE 0 TO Z07. DISPLAY "[" Z07 "]".
           MOVE 0 TO Z08. DISPLAY "[" Z08 "]".
           MOVE 0 TO Z09. DISPLAY "[" Z09 "]".
           MOVE 0 TO Z10. DISPLAY "[" Z10 "]".
           MOVE 0 TO Z11. DISPLAY "[" Z11 "]".
           MOVE 0 TO Z12. DISPLAY "[" Z12 "]".
           MOVE 0 TO Z13. DISPLAY "[" Z13 "]".
           MOVE 0 TO Z14. DISPLAY "[" Z14 "]".
           MOVE 0 TO Z15. DISPLAY "[" Z15 "]".
           MOVE 0 TO Z16. DISPLAY "[" Z16 "]".
           MOVE 0 TO Z17. DISPLAY "[" Z17 "]".
           STOP RUN.

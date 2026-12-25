      *>--- conformance-case
      *> id: picture_category_of_each_character_string
      *> rules: [GR-13.18.40.4-8, 2002-GR-13.16.38.3-1,
      *>    2002-GR-13.16.38.3-3, 2002-GR-13.16.38.3-5,
      *>    2002-GR-13.16.38.3-8, 2002-GR-13.16.38.3-9,
      *>    2014-GR-13.18.40.3-3, 2014-GR-13.18.40.3-8,
      *>    2014-GR-13.18.40.3-9, 2014-GR-14.9.19.3-6,
      *>    2002-GR-13.16.38.4-2, GR-13.18.40.4-9, GR-13.18.40.4-3,
      *>    GR-13.18.40.4-11, GR-13.18.40.4-14, GR-13.18.40.4-13,
      *>    2014-GR-13.18.40.4-2, GR-13.18.40.5-2, 2002-GR-13.16.38.3-2,
      *>    2014-GR-13.18.40.3-2, GR-13.18.40.4-2, 2002-SR-13.16.38.2-27, 2014-SR-13.18.40.2-28, SR-13.18.40.3-30, 2014-GR-14.9.19.3-4,
      *>    GR-13.18.40.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR3: the PICTURE clause gives the item
      *> one of eight categories. INITIALIZE with a REPLACING
      *> phrase per category sets each item from the operand of its
      *> own category (§2002:14.8.19.3), and each operand is
      *> different, so the value of an item names its category.
      *> AAA is alphabetic (GR5): QQQ. XXX alphanumeric: X1Y. XBX
      *> alphanumeric-edited: E, a space, F. 111 boolean (GR8):
      *> 101. NNN national (GR9): KLM. NBN national-edited: U, a
      *> space, V. 999 numeric: 012. ZZ9 numeric-edited: 7 after
      *> two spaces. 99 BLANK WHEN ZERO is numeric-edited by the
      *> clause: 07, not 12.
      *> GR1: each symbol is a national character position in an
      *> item of usage national, so NNN and ZZ9 USAGE NATIONAL have
      *> the length 3, the second's first two positions are
      *> national spaces and its third N"7".
      *> Fails if an item is given another category.
      *> The 2014 text has the same rules: §2014:13.18.40.3 GR3, GR8
      *> and GR9, and §2014:14.9.19.3 for INITIALIZE.
      *> §2023:13.18.40.4 GR8 keeps the rule: 111 is boolean. Fails if
      *> it takes the operand of another category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CATS.
           05  AL PIC AAA.
           05  XA PIC XXX.
           05  XE PIC XBX.
           05  BO PIC 111.
           05  NA PIC NNN.
           05  NE PIC NBN.
           05  NU PIC 999.
           05  ZE PIC ZZ9.
           05  BZ PIC 99 BLANK WHEN ZERO.
       01  NZ PIC ZZ9 USAGE NATIONAL.
       01  BO-X PIC XXX.
       01  NU-X PIC XXX.
       01  L PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE CATS REPLACING
               ALPHABETIC DATA BY "QQQ"
               ALPHANUMERIC DATA BY "X1Y"
               ALPHANUMERIC-EDITED DATA BY "EF"
               BOOLEAN DATA BY B"101"
               NATIONAL DATA BY N"KLM"
               NATIONAL-EDITED DATA BY N"UV"
               NUMERIC DATA BY 12
               NUMERIC-EDITED DATA BY 7
           DISPLAY "AL " AL
           DISPLAY "XA " XA
           DISPLAY "XE " XE
           MOVE BO TO BO-X
           DISPLAY "BO " BO-X
           IF NA = N"KLM"
               DISPLAY "NA KLM"
           ELSE
               DISPLAY "WRONG: NA KLM"
           END-IF
           IF NE = N"U V"
               DISPLAY "NE U V"
           ELSE
               DISPLAY "WRONG: NE U V"
           END-IF
           MOVE NU TO NU-X
           DISPLAY "NU " NU-X
           DISPLAY "ZE " ZE
           DISPLAY "BZ " BZ
           MOVE FUNCTION LENGTH (NA) TO L
           IF L = 3
               DISPLAY "NA LENGTH 3"
           ELSE
               DISPLAY "WRONG: NA LENGTH 3"
           END-IF
           MOVE 7 TO NZ
           MOVE FUNCTION LENGTH (NZ) TO L
           IF L = 3 AND NZ(1:2) = N"  " AND NZ(3:1) = N"7"
               DISPLAY "NZ THREE NATIONAL POSITIONS"
           ELSE
               DISPLAY "WRONG: NZ THREE NATIONAL POSITIONS"
           END-IF
           STOP RUN.

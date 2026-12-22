      *>--- conformance-case
      *> id: pb7891-table-value-of-a-type-below-redefines
      *> rules: [SR-13.18.63.3-16, 2002-SR-13.16.61.2-10,
      *>    2014-SR-13.18.63.2-11, GR-13.18.57.4-1,
      *>    2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> The rule of a VALUE clause below a REDEFINES entry is a rule
      *> of the table format too (§2023:13.18.63.3 SR16: "Syntax rules
      *> 10, 11,12,13,14,and 15 above apply."). The type brings the
      *> table Y and its VALUE clause below B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 Y PIC X OCCURS 2 VALUE "A" FROM (1).
       01 R.
          05 A PIC XX VALUE "QR".
          05 B REDEFINES A.
             10 C TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY Y (1)
           STOP RUN.

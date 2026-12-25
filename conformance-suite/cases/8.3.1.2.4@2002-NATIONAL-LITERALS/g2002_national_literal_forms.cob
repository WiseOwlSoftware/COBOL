      *>--- conformance-case
      *> id: g2002_national_literal_forms
      *> rules: [2002-FMT-8.3.1.2.4.1, 2002-SR-8.3.1.2.4.2-1,
      *>    2014-FMT-8.3.1.2.4.1, 2002-SR-8.3.1.2-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.1 - format 1 N"..." / N'...', accepted (format 2,
      *> NX, is in g2002_national_literal_hex_forms: its digits per
      *> national character are the implementor's).
      *> §2002:8.3.1.2.4.2 SR1 - "greater than zero and less than or
      *> equal to 160 national character positions": N"AB" (2) and the
      *> 160-position literal continued with the floating indicator "-
      *> (§2002:6.1.2) are accepted; the zero-length and 161-position
      *> twins are refused.
      *> §2002:8.3.1.2.4.2 SR3 - N'XY''' holds one apostrophe: XY'.
      *> Each national value is compared, not shown (a national item's
      *> device form is the implementor's).
      *> EXPECTED, DERIVED: 1[EQ] 4[EQ] 5[160].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(3) VALUE N'XY'''.
           01 N2 PIC N(2) VALUE N"AB".
           01 N160 PIC N(160).
           01 L3 PIC 999.
           01 L3X REDEFINES L3 PIC XXX.
       PROCEDURE DIVISION.
           IF N1 = N"XY'" AND N2 = N"AB"
               DISPLAY "1[EQ]"
           ELSE
               DISPLAY "1[NE]"
           END-IF
           MOVE N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB"-
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"-
           "BBBBBBBBBB"
               TO N160
           IF N160(80:2) = N"AB" AND N160(160:1) = N"B"
               DISPLAY "4[EQ]"
           ELSE
               DISPLAY "4[NE]"
           END-IF
           MOVE FUNCTION LENGTH(N160) TO L3
           DISPLAY "5[" L3X "]"
           STOP RUN.

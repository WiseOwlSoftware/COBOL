      *>--- conformance-case
      *> id: usage_national_implied_by_a_value_literal
      *> rules: [SR-13.18.60.3-13, 2014-SR-13.18.60.2-13,
      *>    2002-SR-13.16.58.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR13 a) (2002 SR12, 2014 SR13): with no USAGE
      *> clause, "if the explicit or implicit picture character-string
      *> contains the symbol 'N', a USAGE NATIONAL clause is implied".
      *> W-N has neither clause; its literal N"AB" implies the picture
      *> N(2) (§2023:13.16.3 SR9), and that the usage. So it takes the
      *> storage of C, PIC N(2) USAGE NATIONAL, and the group G-N that
      *> of the group G-C.
      *> Fails if the usage is taken before the picture is implied and
      *> the item is stored with usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USNATIMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-N VALUE N"AB".
       01  C PIC N(2) USAGE NATIONAL.
       01  G-N.
           05  G-N1 VALUE N"AB".
           05  G-N2 PIC X.
       01  G-C.
           05  G-C1 PIC N(2) USAGE NATIONAL.
           05  G-C2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BYTE-LENGTH (W-N) = FUNCTION BYTE-LENGTH (C)
               DISPLAY "ITEM STORED AS NATIONAL"
           ELSE
               DISPLAY "ITEM WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (G-N) = FUNCTION BYTE-LENGTH (G-C)
               DISPLAY "GROUP HOLDS NATIONAL"
           ELSE
               DISPLAY "GROUP WRONG"
           END-IF
           STOP RUN.

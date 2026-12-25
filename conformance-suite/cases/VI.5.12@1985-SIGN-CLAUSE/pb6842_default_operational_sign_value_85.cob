      *>--- conformance-case
      *> id: pb6842_default_operational_sign_value_85
      *> rules: [1985-GR-VI.5.12.4-4, 1985-GR-VI.5.12.4-7]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6842, the portable witness of pb803_sign_default_representation_85. §1985:VI.5.12.4 GR4
      *> (cite.py OK): "A numeric data description entry whose PICTURE contains the character 'S', but to which no
      *> optional SIGN clause applies, has an operational sign, but neither the representation, nor, necessarily, the
      *> position of the operational sign is specified by the character 'S'." So the item HAS an operational sign,
      *> whatever its place and form: the value of -123 is negative, +123 positive, and arithmetic and moves carry the
      *> sign. The program reads no sign character; every value is shown through the numeric-edited item E, a minus
      *> sign insertion picture (§1985:VI.5.9.5 GR6, cite.py OK: '-' gives a space for a positive or zero value, '-' for a negative one).
      *> N1 holds -123 with no SIGN clause, N2 with SIGN IS LEADING (the clause's default is the same latitude),
      *> N3 holds +123.
      *>   N1=-123
      *>   N2=-123
      *>   N3= 123
      *>   SIGNS-KEPT
      *> N1 < 0, N2 < 0 and N3 > 0 are true (SIGNS-KEPT). ADD 200 TO N1 makes +77, shown " 077".
      *> MOVE N2 TO U: "When an unsigned numeric item is the receiving item, the absolute value of the sending operand
      *> is moved and no operational sign is generated for the receiving item" (§1985:VI.6.19.4 GR4b.2, cite.py OK),
      *> so U holds 123.
      *>   N1+200= 077
      *>   U= 123
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC S9(3) VALUE -123.
       01 N2 PIC S9(3) SIGN IS LEADING VALUE -123.
       01 N3 PIC S9(3) VALUE 123.
       01 U  PIC 9(3).
       01 E  PIC -999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N1 TO E
           DISPLAY "N1=" E
           MOVE N2 TO E
           DISPLAY "N2=" E
           MOVE N3 TO E
           DISPLAY "N3=" E
           IF N1 < 0 AND N2 < 0 AND N3 > 0
              DISPLAY "SIGNS-KEPT"
           ELSE
              DISPLAY "SIGNS-LOST"
           END-IF
           ADD 200 TO N1
           MOVE N1 TO E
           DISPLAY "N1+200=" E
           MOVE N2 TO U
           MOVE U TO E
           DISPLAY "U=" E
           STOP RUN.

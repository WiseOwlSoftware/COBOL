      *>--- conformance-case
      *> id: g85_f08_06
      *> rules: [1985-GR-VI.5.12.4-5, 1985-GR-VI.6.19.4-4]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6904: portable. L and T carry SIGN LEADING and SIGN
      *> TRAILING, so GR4 (no SIGN clause applies) does not govern them:
      *> without SEPARATE "The operational sign will be presumed to be
      *> associated with the leading (or, respectively, trailing) digit
      *> position" (§1985:VI.5.12.4 GR5a), and the sign-carrying
      *> character itself is never read here. The two legs that showed a
      *> reference-modified piece of a group holding L or T now compare
      *> it inside the program and DISPLAY a literal naming the outcome.
      *> §1985:VI.5.12.4 GR5 - "The letter 'S' in a PICTURE
      *> character-string is not counted in determining the size of the
      *> item" (GR5b), and "The implementor defines what constitutes
      *> valid sign(s) for data items" (GR5c, so the sign-carrying
      *> character itself is never pinned here).
      *> Expected (derived):
      *>   G1: L PIC S9(3) SIGN LEADING -123, then "|". 'S' not
      *>   counted: L is 3 positions, so G1 (4:1) = "|". The sign is on
      *>   the leading digit, so the other digit positions hold plain
      *>   digits: G1 (2:2) = "23": "L POSITIONS OK".
      *>   G2: T PIC S9(3) SIGN TRAILING -123, then "|": G2 (4:1) = "|",
      *>   G2 (1:2) = "12": "T POSITIONS OK".
      *>   L and T still hold -123: moved to S9(3) SIGN LEADING
      *>   SEPARATE (§1985:VI.6.19.4 GR4b, "Conversion of the
      *>   representation of the sign takes place as necessary"), each
      *>   is "-123" ("The operational signs for positive and negative
      *>   are the standard data format characters", §1985:VI.5.12.4
      *>   GR6c); each is NUMERIC (the sign the compiler stored is
      *>   one of its valid signs) and NEGATIVE (§1985:VI.5.12.4 GR7,
      *>   "conversion takes place automatically" for comparisons).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0806.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  L              PIC S9(3) SIGN IS LEADING VALUE -123.
           05  M1             PIC X VALUE "|".
       01  G2.
           05  T              PIC S9(3) SIGN IS TRAILING VALUE -123.
           05  M2             PIC X VALUE "|".
       01  GS.
           05  S1             PIC S9(3) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       P1.
           IF G1 (4:1) = "|" AND G1 (2:2) = "23"
               DISPLAY "L POSITIONS OK"
           ELSE
               DISPLAY "L POSITIONS WRONG".
           IF G2 (4:1) = "|" AND G2 (1:2) = "12"
               DISPLAY "T POSITIONS OK"
           ELSE
               DISPLAY "T POSITIONS WRONG".
           MOVE L TO S1.
           DISPLAY "L=[" GS "]".
           MOVE T TO S1.
           DISPLAY "T=[" GS "]".
           IF L IS NUMERIC AND L IS NEGATIVE
               DISPLAY "L NUMERIC NEGATIVE"
           ELSE
               DISPLAY "L WRONG".
           IF T IS NUMERIC AND T IS NEGATIVE
               DISPLAY "T NUMERIC NEGATIVE"
           ELSE
               DISPLAY "T WRONG".
           STOP RUN.

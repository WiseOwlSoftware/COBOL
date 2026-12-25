      *>--- conformance-case
      *> id: pb7028_integer_forms_85
      *> rules: [1985-GR-III.2-p141, 1985-GR-III.2-L2.2, 1985-SR-III.2-p142]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: the legal forms of "integer". §1985:III.2 p141
      *> (cite.py: OK): "Integer. (1) A numeric literal that does not
      *> include any digit positions to the right of the decimal point."
      *> §1985:III.2 GRL2.2 (cite.py: OK): "(2) A numeric data item
      *> defined in the Data Division that does not include any digit
      *> positions to the right of the decimal point." §1985:III.2 p142
      *> (cite.py: OK): "Where the term 'integer' appears in the general
      *> formats, integer must be a numeric literal which is an integer,
      *> and it must be neither signed nor zero unless explicitly allowed
      *> by the rules for that format."
      *> The PERFORM ... TIMES format names "integer-1" (literal form)
      *> and identifier-1 (a data item that is an integer), and its
      *> statements are "performed the number of times specified by
      *> integer-1 or by the initial value of the data item referenced by
      *> identifier-1" (§1985:VI.6.21.4 GR10, cite.py: OK).
      *> Derivation: A, PERFORM 3 TIMES (the integer literal 3) adds 1
      *> three times to C, which is 3. B, PERFORM N TIMES with N PIC 99
      *> (no digit positions right of the point) holding 2, adds twice:
      *> C is 2. C, the literal 5 as OCCURS count and as a PICTURE
      *> repetition factor (X(5)) holds five characters: the group T is
      *> five characters long, so the five-character literal moved to it
      *> comes back whole. D, PERFORM PN TIMES with PN PIC 9P, whose
      *> digit positions all lie to the left of the point, holding 10,
      *> adds ten times: C is 10.
      *> How it can fail: a compiler that refuses an integer item as the
      *> TIMES operand, or performs the set a number of times other than
      *> the integer's value, or that takes every item with the symbol
      *> P in its PICTURE for no integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028INT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N      PIC 99 VALUE 2.
       01  PN     PIC 9P VALUE 10.
       01  C      PIC 99 VALUE 0.
       01  C-E    PIC Z9.
       01  T.
           05  TE OCCURS 5 TIMES PIC X.
       01  T2 REDEFINES T PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 3 TIMES
               ADD 1 TO C
           END-PERFORM.
           MOVE C TO C-E.
           DISPLAY "A " C-E.
           MOVE 0 TO C.
           PERFORM N TIMES
               ADD 1 TO C
           END-PERFORM.
           MOVE C TO C-E.
           DISPLAY "B " C-E.
           MOVE "ABCDE" TO T2.
           DISPLAY "C " TE (1) TE (5) " " T.
           MOVE 0 TO C.
           PERFORM PN TIMES
               ADD 1 TO C
           END-PERFORM.
           MOVE C TO C-E.
           DISPLAY "D " C-E.
           STOP RUN.

      *>--- conformance-case
      *> id: perform_operands_numeric_elementary
      *> rules: [SR-14.9.28.3-2, 1985-SR-VI.6.21.3-4,
      *>    2002-SR-14.8.27.2-2, 2014-SR-14.9.27.2-2, 1985-SR-VI.6.21.3-7, 1985-SR-VI.6.21.3-8,
      *>    SR-14.9.28.3-4, 2014-SR-14.9.27.2-5, 2002-SR-14.8.27.2-5,
      *>    SR-14.9.28.3-5, 2014-SR-14.9.27.2-6, 2002-SR-14.8.27.2-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.27.2 SR2: "Each identifier shall reference a
      *> numeric elementary item described in the data division.
      *> Identifier-1 shall be an integer." The legal side: an integer
      *> item, elementary in a group and subscripted, gives the number
      *> of times, and items with a fractional part, which only
      *> identifier-1 may not have, are the VARYING, FROM and BY
      *> operands.
      *>
      *> TIMES: CNT (2) is 3, so P-ADD runs 3 times. V takes 0.5, 1.0
      *> and 1.5 while it is not greater than 1.5, and is 2.0 when the
      *> loop ends.
      *> LIT: the rules that ask for integer literals after FROM and BY
      *> apply where an index-name is specified (§1985:VI.6.21.3 SR7 and
      *> SR8). V is none and no index-name stands after FROM, so 0.5 is
      *> legal in both phrases: V takes 0.5 and 1.0. Fails if a literal
      *> that is no integer is refused there or loses its fraction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  CNT PIC 9 OCCURS 2 TIMES.
       01  C PIC 99 VALUE 0.
       01  C-E PIC Z9.
       01  V PIC 9V9.
       01  F PIC 9V9 VALUE 0.5.
       01  B PIC 9V9 VALUE 0.5.
       01  V-E PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO CNT (1).
           MOVE 3 TO CNT (2).
           PERFORM P-ADD CNT (2) TIMES.
           MOVE C TO C-E.
           DISPLAY "TIMES " C-E.
           PERFORM P-SHOW VARYING V FROM F BY B UNTIL V > 1.5.
           MOVE V TO V-E.
           DISPLAY "END " V-E.
           PERFORM P-SHOW VARYING V FROM 0.5 BY 0.5 UNTIL V > 1.0.
           MOVE V TO V-E.
           DISPLAY "LIT END " V-E.
           STOP RUN.
       P-ADD.
           ADD 1 TO C.
       P-SHOW.
           MOVE V TO V-E.
           DISPLAY "V " V-E.

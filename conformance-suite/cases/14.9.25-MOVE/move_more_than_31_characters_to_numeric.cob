      *>--- conformance-case
      *> id: move_more_than_31_characters_to_numeric
      *> rules: [GR-14.9.25.4-6, 2014-GR-14.9.24.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2014:14.9.24.3 GR6 has the same items a. to c.
      *> §2023:14.9.25.4 GR6 d) 3.: an alphanumeric sender of a numeric
      *> receiver is an unsigned integer. a. "the number of digits is
      *> the number of character positions in the sending data item
      *> unless the number of character positions is greater than 31, in
      *> which case the rightmost 31 character positions are used." c.
      *> of a literal: "only the rightmost 31 characters in the literal
      *> are used."
      *> X33 and the literal have 33 characters and a 9 as the first, so
      *> the value of the rightmost 31 is 1234, and that of all is more
      *> than 9E32. The floating-point receiver, which could hold
      *> either, shows which one is sent. The fixed-point one has 31
      *> digits.
      *> N33 and the national literal are the same 33 characters of
      *> class national, for which a. and c. hold too. Fails if the
      *> limit of 31 is applied to alphanumeric senders only.
      *> b. of a figurative constant: "the number of digits is the same
      *> as the number of digits in the receiving operand": S has six
      *> digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MV33.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X33 PIC X(33) VALUE "900000000000000000000000000001234".
       01 N33 PIC N(33) VALUE N"900000000000000000000000000001234".
       01 F USAGE FLOAT-LONG.
       01 N PIC 9(31).
       01 N-E PIC Z(30)9.
       01 S PIC S9(6).
       01 S-E PIC -(7)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE X33 TO F
           IF F = 1234 DISPLAY "ITEM FLOAT 1234"
               ELSE DISPLAY "ITEM FLOAT WRONG" END-IF
           MOVE X33 TO N
           MOVE N TO N-E
           DISPLAY "ITEM [" N-E "]"
           MOVE 0 TO F N
           MOVE "900000000000000000000000000001234" TO F
           IF F = 1234 DISPLAY "LITERAL FLOAT 1234"
               ELSE DISPLAY "LITERAL FLOAT WRONG" END-IF
           MOVE "900000000000000000000000000001234" TO N
           MOVE N TO N-E
           DISPLAY "LITERAL [" N-E "]"
           MOVE 0 TO F
           MOVE N33 TO F
           IF F = 1234 DISPLAY "NATIONAL ITEM FLOAT 1234"
               ELSE DISPLAY "NATIONAL ITEM FLOAT WRONG" END-IF
           MOVE 0 TO F
           MOVE N"900000000000000000000000000001234" TO F
           IF F = 1234 DISPLAY "NATIONAL LITERAL FLOAT 1234"
               ELSE DISPLAY "NATIONAL LITERAL FLOAT WRONG" END-IF
           MOVE ALL "3" TO S
           MOVE S TO S-E
           DISPLAY "FIGURATIVE [" S-E "]"
           STOP RUN.

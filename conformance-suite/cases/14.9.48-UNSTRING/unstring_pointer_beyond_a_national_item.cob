      *>--- conformance-case
      *> id: unstring_pointer_beyond_a_national_item
      *> rules: [2002-GR-14.8.44.3-15, 2014-GR-14.9.44.3-15,
      *>    GR-14.9.48.4-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO 14.9.48.4 GR15 a): an overflow condition exists when "An
      *> UNSTRING is initiated, and the value in the data item
      *> referenced by identifier-7 is less than 1 or greater than the
      *> number of character positions described for the data item
      *> referenced by identifier-1." S has 8 national character
      *> positions. With the value 9 in P the operation ends at once
      *> (GR16): R and P keep their content and the ON OVERFLOW phrase
      *> is executed. With 8 the last character is examined and moved, P
      *> becomes 9 and there is no overflow.
      *> Fails if the limit is the number of bytes of S, or if the last
      *> position is taken as beyond it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSNATP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC N(8) VALUE N"AB,CD,EF".
       01 R PIC N(3).
       01 P PIC 99.
       01 P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 9 TO P
           PERFORM SPLIT
           MOVE 8 TO P
           PERFORM SPLIT
           STOP RUN.
       SPLIT.
           MOVE P TO P-E
           DISPLAY "POINTER " P-E
           MOVE N"ZZZ" TO R
           UNSTRING S DELIMITED BY N"," INTO R WITH POINTER P
               ON OVERFLOW DISPLAY "  OVERFLOW"
               NOT ON OVERFLOW DISPLAY "  NO OVERFLOW"
           END-UNSTRING
           MOVE P TO P-E
           EVALUATE TRUE
               WHEN R = N"ZZZ" DISPLAY "  R UNCHANGED, POINTER " P-E
               WHEN R = N"F" DISPLAY "  R IS F, POINTER " P-E
               WHEN OTHER DISPLAY "  R IS ANOTHER VALUE, POINTER " P-E
           END-EVALUATE.

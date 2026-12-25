      *>--- conformance-case
      *> id: standard_arithmetic_size_error_of_one_receiver
      *> rules: [2002-GR-14.6.6-4, 2014-GR-14.7.6-4]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.6 GR4: "If standard arithmetic is in effect, a
      *> standard intermediate data item is used", and it is stored in
      *> each resulting data item in the left-to-right order
      *> (§2014:14.7.6 GR4 the same of its standard modes); a size error
      *> on one of them leaves that item unchanged and the next is
      *> processed.
      *> 7 + 5 does not fit A, which keeps 7; B becomes 6 and C 7. The
      *> SIZE ERROR phrase is executed once, at the end.
      *> Fails if, under standard arithmetic, the receiving items after
      *> the one with the size error are not stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SAR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 99 VALUE 1.
       01 C PIC 99 VALUE 2.
       01 A-E PIC Z9.
       01 B-E PIC Z9.
       01 C-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 5 TO A B C
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-ADD
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "[" A-E "][" B-E "][" C-E "]"
           STOP RUN.

*>--- conformance-case
*> id: suite14_hex_alphanumeric_literal
*> rules: [GR-8.3.3.2.4-4, SR-14.9.48.3-1, FMT-8.3.3.2.2,
*>    2002-SR-14.8.44.2-1, 2014-FMT-8.3.1.2.1.1,
*>    2014-GR-8.3.1.2.1.3-4, 2002-GR-8.1.2.1-3, 2014-SR-8.3.1.2-p3,
*>    2014-SR-8.3.1.2.1.2-5]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> The hexadecimal alphanumeric literal in a VALUE clause, in a
      *> relation, in a STRING statement and as an UNSTRING delimiter
      *> (§2014:8.3.1.2.1.3 GR4, §2023:8.3.3.2.4 GR4). Which characters
      *> the digits stand for is the implementor's, so each literal is
      *> compared with the same digits: both quotation symbols and both
      *> cases of the letters are written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14HEXL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC XX VALUE X"4142".
       01 W PIC XX.
       01 S PIC X(5).
       01 A PIC XX.
       01 B PIC XX.
       PROCEDURE DIVISION.
           IF V = X'4142'
               DISPLAY "VALUE EQ"
           ELSE
               DISPLAY "VALUE NE"
           END-IF
           MOVE X"4A4b" TO W
           IF W = x"4a4B"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STRING "AB" X"2C" "CD" DELIMITED BY SIZE INTO S
           UNSTRING S DELIMITED BY X"2C" INTO A B
           DISPLAY "U=[" A "][" B "]"
           STOP RUN.

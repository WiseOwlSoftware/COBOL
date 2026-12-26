      *>--- conformance-case
      *> id: line-that-ends-at-margin-r-85
      *> rules: [1985-GR-IV.7.2.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.7.2.2 p3: "If there is no hyphen in the indicator area
      *> of a line, it is assumed that the first nonblank character in
      *> the line is preceded by a space." Four lines have a character
      *> in column 72, the last one before margin R:
      *>   the entry of A ends with the period there and the entry of B
      *>     begins in column 8;
      *>   the operand A stands there, and the next line holds the
      *>     operand B: the two are A and B, not the item AB;
      *>   the period of a sentence stands there, twice, and the
      *>     paragraph-name of the next line begins in column 8.
      *> Fails if the end of the one line and the beginning of the next
      *> are taken as one character-string, or if a period in column 72
      *> is no separator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3MGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X                                            VALUE "1".
       01  B PIC X VALUE "2".
       01  AB PIC XX VALUE "NO".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OPERANDS "                                         A
           B.
           MOVE "3"                                                TO A.
       NEXT-P.
           DISPLAY "THEN "                                            A.
       LAST-P.
           STOP RUN.

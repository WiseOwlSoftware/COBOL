*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb531_picture_repetition_factor
*> rules: [SR-13.18.40.3-4, SR-13.18.40.3-6]
*> accept: [85]
*> portable: unverified
*>---
      *> kb/Work PB531 / PB532 / PB4304 - THE PICTURE CHARACTER-STRING'S OWN SHAPE, at the earliest edition
      *> WiseOwl COBOL compiles.  SR6 reads identically at 85, 2002, 2014 and 2023; SR4's NUMBER is the edition's
      *> (30 at COBOL-85, 50 at 2002, 63 from 2014: constructs rows picture-string-50-2002 and
      *> picture-string-63-2014, VCR row 7.46), so this witness stays inside the 85 bound and the 2002 and 2014
      *> boundaries have their own (pb4304_picture_string_50_2002, pb4304_picture_string_63_2014).
      *>
      *> 13.18.40.3 SR6 - "An unsigned nonzero integer that is enclosed in parentheses indicates the number of
      *>   consecutive occurrences of the symbol that immediately precedes the left parenthesis. The integer may
      *>   be specified by a constant-name, in which case the length of the integer, not the length of the
      *>   constant-name, is counted toward the maximum number of characters in character-string-1."
      *> 13.18.40.3 SR4 - "The maximum number of characters allowed in character-string-1 is 63." (the 2023
      *>   text; COBOL-85 allowed 30)
      *>
      *> SR6's second sentence is what fixes SR4's reading: the count is over character-string-1 AS WRITTEN,
      *> because the sentence distinguishes the length of the substituted INTEGER from the length of the
      *> constant-name.  The expanded reading would outlaw PIC X(30000), which is written in four characters.
      *>
      *> R1  X(20) - 20 consecutive 'X', so 13.18.40.4 GR4 (the size is "the number of symbols in
      *>     character-string-1 that represent ... character positions") gives 20.
      *> R2  9(5)V9(2) - five integer digit positions and two fractional; GR14 excludes 'V' from the size, so
      *>     the size is 7 and MOVE 12345.67 stores every digit.
      *> R3  the COBOL-85 SR4 BOUNDARY: 30 written characters exactly (10 groups of 'XXX'), which is legal.
      *> R4  X(30000) - four written characters, 30000 character positions: the two rules in one item.
      *> R5  9(1) - the smallest factor SR6 admits.
      *> Each size is asked as a relation (kb/Work PB5108: at 85 a numeric function stands only in an arithmetic expression, so no
      *> DISPLAY operand), and the line shows the expected size only when the relation holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB531RF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC X(20).
       01 R2 PIC 9(5)V9(2).
       01 R3 PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       01 R4 PIC X(30000).
       01 R5 PIC 9(1).
       PROCEDURE DIVISION.
           PB4305-LEAD.
           MOVE "ABC" TO R1.
           IF FUNCTION LENGTH(R1) = 20
               DISPLAY "R1=[" R1 "] SIZE=20"
           ELSE
               DISPLAY "R1 SIZE WRONG"
           END-IF.
           MOVE 12345.67 TO R2.
           IF FUNCTION LENGTH(R2) = 7
               DISPLAY "R2=" R2 " SIZE=7"
           ELSE
               DISPLAY "R2 SIZE WRONG"
           END-IF.
           IF FUNCTION LENGTH(R3) = 30
               DISPLAY "R3-SIZE=30"
           ELSE
               DISPLAY "R3-SIZE WRONG"
           END-IF.
           IF FUNCTION LENGTH(R4) = 30000
               DISPLAY "R4-SIZE=30000"
           ELSE
               DISPLAY "R4-SIZE WRONG"
           END-IF.
           MOVE 7 TO R5.
           IF FUNCTION LENGTH(R5) = 1
               DISPLAY "R5=" R5 " SIZE=1"
           ELSE
               DISPLAY "R5 SIZE WRONG"
           END-IF.
           EXIT PROGRAM.
END PROGRAM PB531RF.

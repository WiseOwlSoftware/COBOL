      *>--- conformance-case
      *> id: r85_collating_sequence_applies_to_contained_programs
      *> rules: [1985-GR-VI.4.4.4-2, 1985-GR-XVI.2.2.4-1,
      *>    1985-GR-IV.6.2.2-p2, 1985-GR-VI.4.4.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.4 GR2: "All clauses of the OBJECT-COMPUTER
      *> paragraph apply to the program in which they are explicitly or
      *> implicitly specified and to any program contained within that
      *> program."
      *> REV lists the characters the programs compare: Z, T, M, B, A,
      *> 9, 3, 0. The outer program names it; its two contained
      *> programs, one directly and one indirectly contained, name
      *> nothing and compare under it: "A" is greater than "Z", "0" is
      *> greater than "A", LOW-VALUE is "Z", the first character of
      *> REV, and "M" lies in the range "Z" THRU "A" of a
      *> condition-name. Under the native sequence A sorts under Z,
      *> LOW-VALUE is not Z, and the range from Z to A is empty.
      *> §1985:VI.4.4.4 GR7: the sequence determines "the truth value of
      *> any nonnumeric comparisons". N3 and N9 are numeric items, so
      *> 3 is less than 9, though REV has the character 9 before 3; X3
      *> and X9 hold the same digits and are nonnumeric: 3 is over 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85CS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "T" "M" "B" "A" "9" "3" "0".
       PROCEDURE DIVISION.
       M.
           CALL "OWN85CS1".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85CS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC X VALUE "A".
       01  Z1 PIC X VALUE "Z".
       01  LV PIC X VALUE LOW-VALUE.
       01  N3 PIC 9 VALUE 3.
       01  N9 PIC 9 VALUE 9.
       01  X3 PIC X VALUE "3".
       01  X9 PIC X VALUE "9".
       PROCEDURE DIVISION.
       M.
           IF A1 > Z1 DISPLAY "DIRECT A OVER Z"
           ELSE DISPLAY "DIRECT A UNDER Z".
           IF LV = Z1 DISPLAY "LOW-VALUE IS Z"
           ELSE DISPLAY "LOW-VALUE IS NOT Z".
           IF N3 < N9 DISPLAY "NUMERIC 3 UNDER 9"
           ELSE DISPLAY "NUMERIC 3 OVER 9".
           IF X3 < X9 DISPLAY "NONNUMERIC 3 UNDER 9"
           ELSE DISPLAY "NONNUMERIC 3 OVER 9".
           CALL "OWN85CS2".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85CS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A2 PIC X VALUE "A".
       01  D2 PIC X VALUE "0".
           88  Z-TO-A VALUE "Z" THRU "A".
       PROCEDURE DIVISION.
       M.
           IF D2 > A2 DISPLAY "INDIRECT 0 OVER A"
           ELSE DISPLAY "INDIRECT 0 UNDER A".
           MOVE "M" TO D2.
           IF Z-TO-A DISPLAY "M IN Z THRU A"
           ELSE DISPLAY "M NOT IN Z THRU A".
           EXIT PROGRAM.
       END PROGRAM OWN85CS2.
       END PROGRAM OWN85CS1.
       END PROGRAM OWN85CS.

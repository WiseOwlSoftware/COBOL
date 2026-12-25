      *>--- conformance-case
      *> id: blank-when-zero-of-a-national-item
      *> rules: [2002-SR-13.16.8.2-2, 2014-SR-13.18.8.2-2,
      *>    SR-13.18.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.8.2 SR2 (§2014:13.18.8.2 SR2, §2023:13.18.8.3 SR2):
      *> "The subject of the entry shall be implicitly or explicitly
      *> described as usage display or usage national." So the clause is
      *> legal for an item of usage national.
      *> Zero gives national spaces and another value its digits. A
      *> compiler that allows usage display alone refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 USAGE NATIONAL BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO N
           PERFORM SHOW-P
           MOVE 5 TO N
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           IF N = N"  "
               DISPLAY "SPACES"
           ELSE
               IF N = N"05"
                   DISPLAY "DIGITS"
               ELSE
                   DISPLAY "WRONG"
               END-IF
           END-IF.

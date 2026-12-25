      *>--- conformance-case
      *> id: 2014-SR-8_4_5_2-2-2
      *> rules: [2014-SR-8.4.5.2-2, 2002-SR-8.4.5.2-2, SR-8.4.6.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.5.2 SR2, the same in §2002:8.4.5.2 SR2 and
      *> §2023:8.4.6.3 SR2: "the program possessing the common attribute
      *> and any programs contained within it may reference the
      *> program-name only if the program possesses the recursive
      *> attribute." S11P is COMMON and RECURSIVE, so it calls itself
      *> once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11O.

       PROCEDURE DIVISION.
           CALL "S11P" AS NESTED.

           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P IS COMMON RECURSIVE PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY "N=" N-E.
           IF N < 2
               CALL "S11P" AS NESTED
           END-IF.
           EXIT PROGRAM.
       END PROGRAM S11P.
       END PROGRAM S11O.

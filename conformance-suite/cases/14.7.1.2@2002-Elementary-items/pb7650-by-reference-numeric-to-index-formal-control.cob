      *>--- conformance-case
      *> id: pb7650-by-reference-numeric-to-index-formal-control
      *> rules: [2002-SR-14.7.1.2.1-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.1 rule 2, for "a program and the NESTED phrase
      *> is specified on the CALL statement": the argument and the
      *> formal parameter "shall have the same BLANK WHEN ZERO,
      *> JUSTIFIED, PICTURE, USAGE, and SIGN clauses". Both X and F are
      *> described USAGE INDEX with no PICTURE, so the pair conforms
      *> and the program runs. By reference F is X (§2002:14.1.3 GR8),
      *> so the contained program's SET of F to the index-name JX at
      *> occurrence 4 sets X, and the occurrence number read back
      *> through IX is 4. A compiler that refuses the pair, or passes
      *> a copy (which leaves occurrence 1), fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7650C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE INDEX.
       01 N PIC 9.
       01 D PIC X.
       01 TB.
          05 TE PIC X OCCURS 9 INDEXED BY IX.
       PROCEDURE DIVISION.
           SET IX TO 1
           SET X TO IX
           CALL "PB7650T" AS NESTED USING BY REFERENCE X
           SET IX TO X
           SET N TO IX
           MOVE N TO D
           DISPLAY D
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7650T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TJ.
          05 TF PIC X OCCURS 9 INDEXED BY JX.
       LINKAGE SECTION.
       01 F USAGE INDEX.
       PROCEDURE DIVISION USING F.
           SET JX TO 4
           SET F TO JX
           GOBACK.
       END PROGRAM PB7650T.
       END PROGRAM PB7650C.

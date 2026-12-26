      *>--- conformance-case
      *> id: corresponding-group-and-numeric-item-of-one-name-85
      *> rules: [1985-GR-VI.6.4.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 GR2: a pair corresponds in ADD and SUBTRACT
      *> CORRESPONDING if "both of the data items are elementary
      *> numeric data items". A is elementary in G1 and a group in G2;
      *> B is a group in G1 and elementary in G2. Neither is a pair,
      *> and K alone is added and subtracted. The groups have no other
      *> names in common. Fails if the rule of MOVE CORRESPONDING, at
      *> least one elementary item, is applied: A1 or B changes, or the
      *> statement is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORGRNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  K PIC 99 VALUE 1.
           05  A PIC 99 VALUE 5.
           05  B.
               10  B1 PIC 99 VALUE 7.
       01  G2.
           05  K PIC 99 VALUE 10.
           05  A.
               10  A1 PIC 99 VALUE 20.
           05  B PIC 99 VALUE 30.
       01  K-E PIC 99B.
       01  A-E PIC 99B.
       01  B-E PIC 99B.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING G1 TO G2.
           PERFORM SHOW-P.
           SUBTRACT CORRESPONDING G1 FROM G2.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE K OF G2 TO K-E.
           MOVE A1 TO A-E.
           MOVE B OF G2 TO B-E.
           DISPLAY K-E A-E B-E.

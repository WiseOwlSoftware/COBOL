      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1-3
      *> rules: [2014-GR-8.4.5.1-3, GR-8.4.6.2.1-3, 2002-GR-8.4.5.1-3,
      *>    1985-GR-X.1.3.8.2-3, 1985-SR-X.4.6.3-2, 2002-GR-10.3-p3,
      *>    2014-GR-10.4-p3, GR-10.4-p3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.1 GR3 b: S11B does not declare X, nor does S11A,
      *> which contains it; S11P, the next one, declares it, so the item
      *> is the one of S11P ("PARNT") and not the one of S11QP, which
      *> contains them.
      *> No one of S11B, S11A and S11P declares Y, but S11QP and S11QR,
      *> which contains S11QP, both do. "This rule is applied to further
      *> containing source elements until a single valid name has been
      *> found": the item is the one of S11QP ("Y-NEAR").
      *> §1985:X.1.3.8.2 (3) gives the same search. Fails if the search
      *> ends at the outermost global declaration.
      *> §2014:8.4.5.1 GR3 (Scope of names). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11QR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y GLOBAL PIC X(6) VALUE "Y-FAR".
       PROCEDURE DIVISION.
       P-1.
           CALL "S11QP".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11QP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "GRAND".
       01 Y GLOBAL PIC X(6) VALUE "Y-NEAR".
       PROCEDURE DIVISION.
       P-1.
           CALL "S11P".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "PARNT".
       PROCEDURE DIVISION.
       P-1.
           CALL "S11A".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11A.
       PROCEDURE DIVISION.
       P-1.
           CALL "S11B".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11B.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY X.
           DISPLAY Y.
           EXIT PROGRAM.
       END PROGRAM S11B.
       END PROGRAM S11A.
       END PROGRAM S11P.
       END PROGRAM S11QP.
       END PROGRAM S11QR.

      *>--- conformance-case
      *> id: suite02_global_redefines_subject_only
      *> rules: [GR-13.18.27.4-3, 2014-GR-13.18.27.3-3,
      *>    2002-GR-13.16.25.3-3, GR-13.16.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.4 GR3 (§2014:13.18.27.3 GR3,
      *> §2002:13.16.25.3 GR3): in an entry with REDEFINES "it is
      *> only the subject of that REDEFINES clause that possesses
      *> the global attribute." In P1 the global B redefines A,
      *> which is not global. P2, contained in P1, thus finds the A
      *> of P0 and the B of P1.
      *> A compiler that makes the A of P1 global prints ABCD ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02GR0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "OUTR" GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S02GR1"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02GR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  B REDEFINES A PIC X(4) GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S02GR2"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02GR2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A " " B
           EXIT PROGRAM.
       END PROGRAM S02GR2.
       END PROGRAM S02GR1.
       END PROGRAM S02GR0.

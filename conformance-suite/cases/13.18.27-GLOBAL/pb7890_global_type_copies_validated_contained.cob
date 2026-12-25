      *>--- conformance-case
      *> id: pb7890_global_type_copies_validated_contained
      *> rules: [GR-13.18.57.4-1, 2002-GR-13.16.55.3-1,
      *>    2014-GR-13.18.57.3-1, SR-8.4.2.2.1-5,
      *>    GR-13.18.27.4-2, 2002-SR-8.4.1.1-5, 2014-SR-8.4.1.1-5]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> kb/Work PB7890.
      *> Two GLOBAL records of one type, validated by a contained
      *> program that declares its own KD and LIM. The clauses of each
      *> record name the members of that record (§2023:8.4.2.2.1 SR5),
      *> as the program that declares the records sees them.
      *> DERIVATION: R1 "A2030": KD is "A", so V is processed, and 20 >
      *> 30 is false: valid. R2 "A2010": 20 > 10: invalid. Q, an entry
      *> the contained program describes with the container's GLOBAL
      *> type, is "A2010" too: invalid.
      *> Fails if a name in a clause of the type is looked up in the
      *> contained program instead of in the one that declares the
      *> type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF GLOBAL.
          05 KD PIC X.
          05 V PIC 9(2) PRESENT WHEN KD = "A"
             INVALID WHEN V > LIM.
          05 LIM PIC 9(2).
       01 R1 GLOBAL TYPE T.
       01 R2 GLOBAL TYPE T.
       01 S1 GLOBAL PIC X
          VALIDATE-STATUS "E" WHEN ERROR FOR V OF R1.
       01 S2 GLOBAL PIC X
          VALIDATE-STATUS "E" WHEN ERROR FOR V OF R2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7890F"
           DISPLAY "[" S1 "][" S2 "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KD PIC X VALUE "Z".
       01 LIM PIC 9 VALUE 1.
       01 Q TYPE T.
       01 QS PIC X VALIDATE-STATUS "E" WHEN ERROR FOR V OF Q.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A2030" TO R1
           MOVE "A2010" TO R2 Q
           VALIDATE R1 R2 Q
           DISPLAY "[" QS "]"
           EXIT PROGRAM.
       END PROGRAM PB7890F.
       END PROGRAM PB7890E.

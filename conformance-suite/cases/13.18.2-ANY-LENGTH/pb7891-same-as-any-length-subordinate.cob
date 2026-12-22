      *>--- conformance-case
      *> id: pb7891-same-as-any-length-subordinate
      *> rules: [SR-13.18.2.3-2, 2002-SR-13.16.2.2-1,
      *>    GR-13.18.49.4-1, 2002-GR-13.16.47.3-1,
      *>    2014-GR-13.18.49.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> H takes the ANY LENGTH clause of A (§2023:13.18.49.4 GR1) at
      *> level 5. §2023:13.18.2.3 SR2 allows it "only in an elementary
      *> level 1 entry in the linkage section".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X ANY LENGTH.
       01 G.
          05 H SAME AS A.
       PROCEDURE DIVISION USING A G.
       SUB-PARA.
           GOBACK.
       END PROGRAM SUB1.
       END PROGRAM PB7891B.

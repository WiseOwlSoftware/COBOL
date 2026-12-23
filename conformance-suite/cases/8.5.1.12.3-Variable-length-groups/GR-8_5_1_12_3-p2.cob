      *>--- conformance-case
      *> id: GR-8_5_1_12_3-p2
      *> rules: [GR-8.5.1.12.3-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.12.3. Equal length with compatible elements. A
      *> refusal: WiseOwl refuses the program at 2023 with COBOL1931; a
      *> compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
             10 TA PIC X DYNAMIC LENGTH.
             10 TB PIC X(2).
       01 G2.
          05 U OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
             10 UB PIC X(2).
             10 UA PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE G1 TO G2
           STOP RUN.

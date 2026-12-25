      *>--- conformance-case
      *> id: 2002-RV-15_63-T1_1
      *> rules: [2014-RV-15.6-T22.75,
      *>    2014-RV-15.81-T1.1, 2002-RV-15.71-T1.1, 2002-RV-15.47-T1.4,
      *>    2002-RV-15.51-T1.4, 2014-RV-15.55-T1.4, 2014-RV-15.59-T1.4,
      *>    2002-RV-15.5-T22.66]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of SUM, MAX and MIN for integer arguments
      *> (§2002:15.71 Table 1 row 1, §2002:15.47 Table 1 row 4,
      *> §2002:15.51 Table 1 row 4): each stands as an argument of MOD
      *> or FACTORIAL, which shall be integers. Of type numeric the
      *> reference is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A        PIC 9(4) VALUE 7.
       01  W-B        PIC 9(4) VALUE 8.
       01  R1         PIC 9(4).
       01  R2         PIC 9(4).
       01  R3         PIC 9(4).
       01  R1-E PIC ZZZ9.
       01  R2-E PIC ZZZ9.
       01  R3-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION MOD (FUNCTION SUM (W-A W-B) 4)
           COMPUTE R2 = FUNCTION FACTORIAL (FUNCTION MAX (2 3))
           COMPUTE R3 = FUNCTION MOD (FUNCTION MIN (W-B 11) 5)
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MOVE R2 TO R2-E
           DISPLAY R2-E
           MOVE R3 TO R3-E
           DISPLAY R3-E
           STOP RUN.

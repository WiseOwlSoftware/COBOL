      *>--- conformance-case
      *> id: arithmetic_clause_does_not_reach_the_next_program
      *> rules: [GR-11.9.5.2-4, 2014-GR-11.9.4.2-5, GR-11.9.4-1,
      *>    2014-GR-11.9.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:11.9.5.2 GR4 (§2014:11.9.4.2 GR5): "If the ARITHMETIC
      *> clause is not specified in this source element or a
      *> containing source element, it is as if the ARITHMETIC
      *> clause were specified with the NATIVE phrase."
      *> The first program says ARITHMETIC IS STANDARD-DECIMAL. The
      *> second one is not contained in it and has no OPTIONS
      *> paragraph, so its arithmetic is native. The third one says
      *> NATIVE and computes the same. The techniques of native
      *> arithmetic are the implementor's, so no digit is an
      *> expected value: the first program compares the results of
      *> the other two.
      *> Fails if the mode of the first program of the compilation
      *> group stays in force for the next one, where the two
      *> methods disagree in the 30 decimals kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108AM.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-RES.
          05 A-R PIC -9.9(30) OCCURS 5 TIMES.
       01 B-RES.
          05 B-R PIC -9.9(30) OCCURS 5 TIMES.
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M108AN" USING A-RES
           CALL "M108AV" USING B-RES
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF A-R (I) = B-R (I)
                   DISPLAY "SAME"
               ELSE
                   DISPLAY "DIFFERENT " A-R (I) " " B-R (I)
               END-IF
           END-PERFORM
           STOP RUN.
       END PROGRAM M108AM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108AN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(4) VALUE 3.
       01 S PIC S9V9(30).
       LINKAGE SECTION.
       01 RES.
          05 R PIC -9.9(30) OCCURS 5 TIMES.
       PROCEDURE DIVISION USING RES.
       MAIN-P.
           COMPUTE S = 1 / T * 3
           MOVE S TO R (1)
           COMPUTE S = 2 / T / T * 9
           MOVE S TO R (2)
           COMPUTE S = (2 ** 0.5) ** 2
           MOVE S TO R (3)
           COMPUTE S = FUNCTION SQRT (2)
           MOVE S TO R (4)
           COMPUTE S = FUNCTION SQRT (3) / 7
           MOVE S TO R (5)
           GOBACK.
       END PROGRAM M108AN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108AV.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(4) VALUE 3.
       01 S PIC S9V9(30).
       LINKAGE SECTION.
       01 RES.
          05 R PIC -9.9(30) OCCURS 5 TIMES.
       PROCEDURE DIVISION USING RES.
       MAIN-P.
           COMPUTE S = 1 / T * 3
           MOVE S TO R (1)
           COMPUTE S = 2 / T / T * 9
           MOVE S TO R (2)
           COMPUTE S = (2 ** 0.5) ** 2
           MOVE S TO R (3)
           COMPUTE S = FUNCTION SQRT (2)
           MOVE S TO R (4)
           COMPUTE S = FUNCTION SQRT (3) / 7
           MOVE S TO R (5)
           GOBACK.
       END PROGRAM M108AV.

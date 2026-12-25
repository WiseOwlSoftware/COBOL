      *>--- conformance-case
      *> id: arithmetic_standard_does_not_reach_the_next_program
      *> rules: [2002-GR-11.8.4.2-3, 2002-GR-11.8.3-1,
      *>    2014-GR-11.9.4.2-5]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:11.8.4.2 GR3: "If the ARITHMETIC clause is not
      *> specified in this source element or a containing source
      *> element, it is as if the ARITHMETIC clause were specified
      *> with the NATIVE phrase." §2002:11.8.3 GR1: the clauses
      *> "apply to the source element in which they are specified
      *> and to all source elements contained in that source
      *> element".
      *> The first program says ARITHMETIC IS STANDARD. The second
      *> one is not contained in it and has no OPTIONS paragraph, so
      *> its arithmetic is native. The third one says NATIVE and
      *> computes the same. The techniques of native arithmetic are
      *> the implementor's, so no digit is an expected value: the
      *> first program compares the results of the other two.
      *> Fails if the mode of the first program of the compilation
      *> group stays in force for the next one, where the two
      *> methods disagree in the 30 decimals kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108SM.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-RES.
          05 A-R PIC -9.9(30) OCCURS 5 TIMES.
       01 B-RES.
          05 B-R PIC -9.9(30) OCCURS 5 TIMES.
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M108SN" USING A-RES
           CALL "M108SV" USING B-RES
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF A-R (I) = B-R (I)
                   DISPLAY "SAME"
               ELSE
                   DISPLAY "DIFFERENT " A-R (I) " " B-R (I)
               END-IF
           END-PERFORM
           STOP RUN.
       END PROGRAM M108SM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108SN.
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
       END PROGRAM M108SN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108SV.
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
       END PROGRAM M108SV.

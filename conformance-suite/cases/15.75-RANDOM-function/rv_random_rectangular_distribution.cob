      *>--- conformance-case
      *> id: rv_random_rectangular_distribution
      *> rules: [RV-15.75.1-p1, 2002-RV-15.5-T22.57, 2002-RV-15.62-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.75.1: RANDOM returns a value "from a
      *> rectangular distribution". 20000 draws fill ten equal
      *> intervals of [0, 1) with about 2000 each. The band of 300 is
      *> about 7 standard deviations, so no uniform generator fails it;
      *> a skewed one (the square of a uniform value) prints SKEWED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVRECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC 9V9(9).
       01 I    PIC 9(5).
       01 B    PIC 99.
       01 TB.
          05 C PIC 9(5) OCCURS 10 VALUE 0.
       01 BAD-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION RANDOM(1).
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20000
               COMPUTE R = FUNCTION RANDOM
               COMPUTE B = R * 10 + 1
               ADD 1 TO C(B)
           END-PERFORM.
           PERFORM VARYING B FROM 1 BY 1 UNTIL B > 10
               IF C(B) < 1700 OR C(B) > 2300
                   MOVE "Y" TO BAD-FLAG
               END-IF
           END-PERFORM.
           IF BAD-FLAG = "N"
               DISPLAY "UNIFORM"
           ELSE
               DISPLAY "SKEWED"
           END-IF.
           STOP RUN.

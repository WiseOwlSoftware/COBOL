      *>--- conformance-case
      *> id: 2002-AR-15_62_2-4
      *> rules: [2002-AR-15.62.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.62.2 AR4: "If the first reference to this function in
      *> the run unit does not specify argument-1, the seed value is
      *> defined by the implementor." The first reference to the
      *> function in the run unit has no argument. Which value it
      *> returns is the implementor's. §2002:15.62.3 RV1: "The returned
      *> value is greater than or equal to zero and less than one",
      *> which holds for it and for the reference after it.
      *> A compiler that refuses a first reference without an argument,
      *> or that has no seed for it and fails, does not display the two
      *> lines. One that returns a value outside the range displays OUT
      *> OF RANGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC S9V9(9) VALUE 0.
       01 R2 PIC S9V9(9) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION RANDOM
           IF R1 >= 0 AND R1 < 1
               DISPLAY "FIRST IN RANGE"
           ELSE
               DISPLAY "FIRST OUT OF RANGE"
           END-IF
           COMPUTE R2 = FUNCTION RANDOM
           IF R2 >= 0 AND R2 < 1
               DISPLAY "SECOND IN RANGE"
           ELSE
               DISPLAY "SECOND OUT OF RANGE"
           END-IF
           STOP RUN.

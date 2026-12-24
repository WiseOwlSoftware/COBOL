      *>--- conformance-case
      *> id: 2002-RV-15_69-p2-legal
      *> rules: [2002-RV-15.69-p2, 2014-RV-15.79-p2]
      *> accept: [2002, 2014]
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.69 p2: "The function type is alphanumeric." The legal
      *> side: the result of STANDARD-COMPARE is reference-modified and
      *> moved to an alphanumeric item, which a numeric function does
      *> not allow. A compiler that takes the function as numeric
      *> refuses the program. The test 2002-RV-15_69-p2 holds the
      *> refusal of the function in an arithmetic expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R      PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE ("A" "A") (1:1) TO W-R
           DISPLAY "STANDARD-COMPARE ACCEPTED"
           STOP RUN.

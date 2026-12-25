      *>--- conformance-case
      *> id: concat_of_a_strong_group_is_alphanumeric
      *> rules: [RV-15.6-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:15.6 p5: "When the type of the argument determines the
      *> type of the function, the function is an alphanumeric function
      *> when any of the arguments is strongly-typed, even when all the
      *> arguments of the function are of the same type."
      *> The arguments determine the type of CONCAT (§2023:15.18.1).
      *> A1 is alphabetic and P, a later argument, is a strongly-typed
      *> group whose item is alphabetic too, so the function is
      *> alphanumeric. An alphanumeric value may be moved to a numeric
      *> item and an alphabetic one may not (§2023:14.9.25.3 Table 16),
      *> so a compiler that takes the type from argument-1, or from the
      *> items of the group, refuses the MOVE to N3. That MOVE is not
      *> executed, because the value ABC is no number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRCONC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-AL TYPEDEF STRONG.
          05 T-A PIC A(2).
       01 P TYPE T-AL.
       01 A1 PIC A VALUE "A".
       01 X PIC X(4).
       01 N3 PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "BC" TO T-A OF P
           MOVE FUNCTION CONCAT(A1 P) TO X
           DISPLAY "[" X "]"
           IF A1 = "Z"
               MOVE FUNCTION CONCAT(A1 P) TO N3
           END-IF
           DISPLAY "END"
           STOP RUN.

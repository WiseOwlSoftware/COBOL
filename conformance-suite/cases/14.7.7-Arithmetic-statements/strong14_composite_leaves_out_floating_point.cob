      *>--- conformance-case
      *> id: strong14_composite_leaves_out_floating_point
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2014:14.7.6 rule 2 b (§2023:14.7.7 rule 2 b): when any of the
      *> operands is an intrinsic function, an item of a floating-point
      *> usage, or a floating-point literal, "the composite of all
      *> other operands shall not contain more than 31 digits". A alone
      *> fills the 31 digits. So every statement is legal only because
      *> the function, the FLOAT-LONG item and the floating-point
      *> literal are left out; a compiler that counts one of them, with
      *> its fraction or with its 41 integer digits, refuses the
      *> program. The sum with 1.0E+40 has no room in R: the size error
      *> phrase is executed. The other results are the whole parts of
      *> 9.14..., 8.5, 3.5, 15 and 2.4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 F USAGE FLOAT-LONG VALUE 2.5E0.
       01 R PIC 9(31) VALUE 0.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1.0E+40 A GIVING R
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-ADD
           ADD FUNCTION PI A GIVING R
           MOVE R TO E
           DISPLAY "FUNCTION " E
           ADD F A GIVING R
           MOVE R TO E
           DISPLAY "ADD      " E
           SUBTRACT F FROM A GIVING R
           MOVE R TO E
           DISPLAY "SUBTRACT " E
           MULTIPLY F BY A GIVING R
           MOVE R TO E
           DISPLAY "MULTIPLY " E
           DIVIDE A BY F GIVING R
           MOVE R TO E
           DISPLAY "DIVIDE   " E
           STOP RUN.

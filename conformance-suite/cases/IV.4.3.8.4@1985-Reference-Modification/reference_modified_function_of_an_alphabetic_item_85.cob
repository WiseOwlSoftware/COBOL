      *>--- conformance-case
      *> id: reference_modified_function_of_an_alphabetic_item_85
      *> rules: [1985-GR-IV.4.3.8.4.4-5]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.4.4 GR5: "When a function is referenced, the
      *> unique data item has the class and category of alphanumeric."
      *> The NUMERIC test may not be used with an alphabetic item
      *> (§1985:VI.6.3.1.2), so the first condition is legal because
      *> the item is alphanumeric, though the argument of the function
      *> is alphabetic. The test
      *> pb5881-refmod-alphabetic-numeric-test-85 has the same
      *> condition with AB (1:2), which is refused.
      *> A compiler that gives the item the class of the argument
      *> refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB PIC A(5) VALUE "abcde".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION UPPER-CASE (AB) (1:2) NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF.
           IF FUNCTION UPPER-CASE (AB) (4:2) = "DE"
               DISPLAY "DE"
           ELSE
               DISPLAY "OTHER CHARACTERS"
           END-IF.
           STOP RUN.

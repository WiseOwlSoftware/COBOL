*>--- conformance-case
*> id: pb3565-compute-numeric-receiver-boolean-function
*> rules: [SR-14.9.8.3-2, RV-15.13.1-p2, 2014-SR-14.9.7.2-2,
*>    2014-RV-15.12-p2, 2002-RV-15.11-p2, GR-15.2-p1,
*>    2014-GR-15.2-2,
*>    2002-GR-15.1-2]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The type of the function makes its reference a boolean
*>    expression, so the statement is COMPUTE format 2, whose SR2 the
*>    numeric receiving item violates"}
*> control: pb3565_compute_boolean_receiver_boolean_function_control
*> source-format: free
*>---
      *> kb/Work PB3565 - a sole boolean function-identifier is a boolean
      *> expression (ISO 8.8.2; 15.2 2), so the statement is COMPUTE Format
      *> 2, whose receiver "shall reference an elementary boolean data item"
      *> (ISO 14.9.8.3 SR2). The numeric receiver N is refused (COBOL1511),
      *> never stored into; Format 1 admits no boolean operand either
      *> (8.8.1.1), so there is no reading that accepts it.
      *> §2023:15.13.1: "The function type is boolean." A compiler for
      *> which the function is an integer accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3565NR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION BOOLEAN-OF-INTEGER(5, 8) *> <<
           STOP RUN.

*>--- conformance-case
*> id: pb7996_all_literal_argument_without_function
*> rules: [SR-8.4.3.2.3-2, SR-8.4.3.2.3-8, SR-8.3.3.6.3-1, 2002-SR-8.4.2.2.2-2, 2002-SR-8.4.2.2.2-6,
*>    2014-SR-8.4.2.2.2-2, 2014-SR-8.4.2.2.2-8]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> ISO §2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a literal, a boolean expression, or an arithmetic
*> expression"; §2023:8.3.3.6.3 SR1: "A figurative constant may be used whenever 'literal' appears in a format or when a
*> rule allows it". SR2 lets the word FUNCTION be omitted and changes nothing in the argument list, so the ALL formats of
*> a figurative constant are arguments with and without the word. Each pair prints the same value twice.
*>   LENGTH (ALL "abc") = 3 (§2023:8.3.3.6.4 GR3c; LENGTH (ALL SPACES) = 1 (GR3 b); MAX (A ALL "B") with A = "A" is "B".
IDENTIFICATION DIVISION.
PROGRAM-ID. RC26ALL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X VALUE "A".
01 T PIC 9.
01 U PIC 9.
PROCEDURE DIVISION.
M.
  MOVE FUNCTION LENGTH (ALL "abc") TO T
  MOVE LENGTH (ALL "abc") TO U
  DISPLAY "LENGTH=" T U
  MOVE FUNCTION LENGTH (ALL SPACES) TO T
  MOVE LENGTH (ALL SPACES) TO U
  DISPLAY "SPACES=" T U
  DISPLAY "MAX=" FUNCTION MAX (A ALL "B") MAX (A ALL "B")
  DISPLAY "LOWER=" FUNCTION LOWER-CASE (ALL "AB") LOWER-CASE (ALL "AB")
  STOP RUN.

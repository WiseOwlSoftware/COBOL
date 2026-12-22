      *>--- conformance-case
      *> id: pb7805_function_argument_is_an_expression
      *> rules: [SR-8.4.3.2.3-8, 2002-SR-8.4.2.2.2-6,
      *>    2014-SR-8.4.2.2.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO rule on argument-1 of a function-identifier (2002
      *> 8.4.2.2.2 SR6, 2014 8.4.2.2.2 SR8, 2023 8.4.3.2.3 SR8): an
      *> identifier and an arithmetic expression are arguments. ADD1F
      *> returns its argument and 1: 1 + 1 = 2, 1 * 5 + 1 = 6.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADD1F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1.
           GOBACK.
       END FUNCTION ADD1F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGCTL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADD1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC 9 OCCURS 3.
       01 A PIC 9(4) VALUE 1.
       01 R PIC 9(4).
       01 ED PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ADD1F(A)
           MOVE R TO ED
           DISPLAY ED
           COMPUTE R = FUNCTION ADD1F(A * 5)
           MOVE R TO ED
           DISPLAY ED
           STOP RUN.
       END PROGRAM ARGCTL.

      *>--- conformance-case
      *> id: function_argument_is_a_relation_control
      *> rules: [SR-8.4.3.2.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Control of function-argument-is-a-relation: the argument is
      *> the identifier. §2023:8.4.3.2.3 SR8. 12 + 1 is 13.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FCNDAC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       01  L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1
           GOBACK.
       END FUNCTION FCNDAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCNDAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FCNDAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(4) VALUE 12.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE E = FUNCTION FCNDAC (A)
           DISPLAY E
           STOP RUN.
       END PROGRAM PCNDAC.

      *>--- conformance-case
      *> id: flag_02_turn_and_a_user_function_control
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 b (§2014:7.3.11.3 GR4 b): "A TURN directive
      *> for EC-ALL, EC-PROGRAM, EC-PROGRAM-ARG-OMITTED. or
      *> EC-PROGRAM-NOT-FOUND shall be flagged if" (1.) "the source
      *> element calls any function".
      *> The directive stands in the first program, which calls no
      *> function. The function call of the second program is in another
      *> source element and does not count: the control of
      *> flag_02_turn_and_a_user_function, which fails when the marked
      *> line is flagged here too, as by a compiler that looks for a
      *> function call anywhere in the compilation group.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UFTRNCF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A RETURNING R.
       F-P.
           COMPUTE R = A + 1
           GOBACK.
       END FUNCTION UFTRNCF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFTRNC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UFTRNCF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 3.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-PROGRAM CHECKING ON
           COMPUTE N = K + 1
           DISPLAY "FIRST " N
           CALL "UFTRNC2"
           STOP RUN.
       END PROGRAM UFTRNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFTRNC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UFTRNCF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 7.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = UFTRNCF (K)
           DISPLAY "SECOND " N
           GOBACK.
       END PROGRAM UFTRNC2.

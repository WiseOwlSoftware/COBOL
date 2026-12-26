      *>--- conformance-case
      *> id: flag_02_turn_and_a_user_function
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_turn_and_a_user_function_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 b (§2014:7.3.11.3 GR4 b): "A TURN directive
      *> for EC-ALL, EC-PROGRAM, EC-PROGRAM-ARG-OMITTED. or
      *> EC-PROGRAM-NOT-FOUND shall be flagged if" (1.) "the source
      *> element calls any function".
      *> The first program, where the directive stands, calls a
      *> user-defined function and no intrinsic one. No source element
      *> of the group calls an intrinsic function. Fails if only a call
      *> of an intrinsic function makes the directive one to flag. In
      *> the control, flag_02_turn_and_a_user_function_control, the
      *> first program calls no function and the second one does.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UFTRNFF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A RETURNING R.
       F-P.
           COMPUTE R = A + 1
           GOBACK.
       END FUNCTION UFTRNFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFTRNF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UFTRNFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 3.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
<<     >>TURN EC-PROGRAM CHECKING ON
           COMPUTE N = UFTRNFF (K)
           DISPLAY "FIRST " N
           CALL "UFTRNF2"
           STOP RUN.
       END PROGRAM UFTRNF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFTRNF2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UFTRNFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 7.
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = UFTRNFF (K)
           DISPLAY "SECOND " N
           GOBACK.
       END PROGRAM UFTRNF2.

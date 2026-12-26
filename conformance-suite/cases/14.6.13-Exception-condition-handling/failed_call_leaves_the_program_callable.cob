      *>--- conformance-case
      *> id: failed_call_leaves_the_program_callable
      *> rules: [GR-14.6.13.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.3: if the call of a program "fails prior to the
      *> execution of any statement within the program", then "All
      *> resources allocated during the call, activation or invocation
      *> are released". W4 has four characters and the formal parameter
      *> two. Both programs check, so the CALL with W4 sets
      *> EC-PROGRAM-ARG-MISMATCH (§2023:14.9.4.4 GR3 d) and FCRB does
      *> not run: EXC 1.
      *> CALL 2 has an argument that conforms. FCRB is not in the
      *> active state, though the call before it failed, so it runs, in
      *> its initial state: RUN 1. CALL 3 fails as CALL 1 did. FCRB
      *> can then be canceled, and CALL 4 finds it in its initial state
      *> again: RUN 1.
      *> Fails if a call that fails leaves the program in the active
      *> state: CALL 2 is then a recursive call, the condition
      *> EC-PROGRAM-RECURSIVE-CALL, EXC 2.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W4 PIC X(4) VALUE "ABCD".
       01 W2 PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "FCRB" USING W4
               ON EXCEPTION
                   DISPLAY "EXC 1"
                   DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "NOT EXC 1"
           END-CALL
           CALL "FCRB" USING W2
               ON EXCEPTION
                   DISPLAY "EXC 2"
                   DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "NOT EXC 2"
           END-CALL
           CALL "FCRB" USING W4
               ON EXCEPTION
                   DISPLAY "EXC 3"
                   DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "NOT EXC 3"
           END-CALL
           CANCEL "FCRB"
           CALL "FCRB" USING W2
               ON EXCEPTION
                   DISPLAY "EXC 4"
                   DISPLAY FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "NOT EXC 4"
           END-CALL
           STOP RUN.
       END PROGRAM FCRA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RUNS PIC 9 VALUE 0.
       01 RUNS-ED PIC Z.
       LINKAGE SECTION.
       01 L PIC X(2).
       PROCEDURE DIVISION USING L.
       S-P.
           ADD 1 TO RUNS
           MOVE RUNS TO RUNS-ED
           DISPLAY "RUN " RUNS-ED " " L
           GOBACK.
       END PROGRAM FCRB.

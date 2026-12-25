      *>--- conformance-case
      *> id: move_function_sender_evaluated_once
      *> rules: [GR-14.9.25.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.4 GR1: "If identifier-1 is reference-modified,
      *> subscripted, or is a function-identifier, the reference
      *> modifier, subscript, or function-identifier is evaluated only
      *> once, immediately before data is moved to the first of the
      *> receiving operands."
      *> NEXTNO adds 1 to the external item CNT and returns it. One MOVE
      *> to three receivers activates it once: each has 1 and CNT is 1.
      *> The next MOVE gives 2. Fails if the function is activated for
      *> each receiver (1, 2, 3).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NEXTNO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           ADD 1 TO CNT
           MOVE CNT TO R
           GOBACK.
       END FUNCTION NEXTNO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVFNONCE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NEXTNO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 EXTERNAL.
       01 A PIC X.
       01 B PIC X.
       01 C PIC X.
       01 CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO CNT
           MOVE NEXTNO TO A B C
           MOVE CNT TO CNT-E
           DISPLAY "FIRST " A B C " ACTIVATIONS " CNT-E
           MOVE NEXTNO TO A
           DISPLAY "SECOND " A
           STOP RUN.
       END PROGRAM MVFNONCE.

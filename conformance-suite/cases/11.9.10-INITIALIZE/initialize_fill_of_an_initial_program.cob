      *>--- conformance-case
      *> id: initialize_fill_of_an_initial_program
      *> rules: [GR-11.9.10.4-6]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:11.9.10.4 GR6: "The initializing of the data items
      *> takes place immediately after the space is allocated." The
      *> working-storage of an INITIAL program is in its initial
      *> state at every call, so the fill is there again at the
      *> second call. That of the other program is in the initial
      *> state at the first call only, and W keeps the value that
      *> the program stored.
      *> Fails if the fill is laid once when a program is loaded
      *> (INITIAL KEEP), or at each activation of any program (the
      *> last line LASTING FILLED).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108IM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M108IA"
           CALL "M108IA"
           CALL "M108IB"
           CALL "M108IB"
           STOP RUN.
       END PROGRAM M108IM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108IA IS INITIAL.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = ALL X"5A" DISPLAY "INITIAL FILLED"
           ELSE DISPLAY "INITIAL " W END-IF
           MOVE "KEEP" TO W
           GOBACK.
       END PROGRAM M108IA.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108IB.
       OPTIONS.
           INITIALIZE WORKING-STORAGE TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = ALL X"5A" DISPLAY "LASTING FILLED"
           ELSE DISPLAY "LASTING " W END-IF
           MOVE "KEEP" TO W
           GOBACK.
       END PROGRAM M108IB.

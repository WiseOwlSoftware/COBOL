      *>--- conformance-case
      *> id: w85_l1c30_stop_run_from_called_program
      *> rules: [1985-GR-VI.6.24.4-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c30_stop_run_from_called_program, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.6.24.4 GR1 "If the RUN phrase is specified,
      *>     execution of the run unit ceases and control"
      *> ISO §2023:14.9.42.4 GR6 — STOP RUN ends the whole run unit
      *>   "6) Execution of the run unit terminates and control is
      *>   transferred to the operating system."
      *>   cite.py --check 14.9.42.4 "Execution of the run unit
      *>     terminates and control is transferred to the operating
      *>     system." -> OK §2023:14.9.42.4 GR6
      *> The STOP RUN executes in a CALLed program, two levels below
      *> the main program's out-of-line PERFORM. GR6 terminates the RUN
      *> UNIT, not merely the called program (that would be EXIT
      *> PROGRAM / GOBACK, which return to the caller) and not merely
      *> the PERFORM range: no statement after it anywhere runs.
      *> DERIVATION of every .out line:
      *>   MAIN-BEFORE    - L1C30M runs first
      *>   SUB-BEFORE     - PERFORM P1 -> CALL "L1C30O" -> first DISPLAY
      *>   (nothing else) - STOP RUN in L1C30O: SUB-AFTER, the caller's
      *>                    MAIN-AFTER-CALL and MAIN-AFTER-PERFORM are
      *>                    never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30M85.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "MAIN-BEFORE".
           PERFORM P1.
           DISPLAY "MAIN-AFTER-PERFORM".
           STOP RUN.
       P1.
           CALL "L1C30O".
           DISPLAY "MAIN-AFTER-CALL".
       END PROGRAM L1C30M85.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30O.
       PROCEDURE DIVISION.
       SUB-MAIN.
           DISPLAY "SUB-BEFORE".
           STOP RUN.
       SUB-TAIL.
           DISPLAY "SUB-AFTER".
           EXIT PROGRAM.
       END PROGRAM L1C30O.

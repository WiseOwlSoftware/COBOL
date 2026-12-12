      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5074-stop-all-literal-at-85
      *> rules: [FMT-14.9.42.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - 1985 VI.6.24.3 SR1: "Literal-1 must not be a
      *>   figurative constant that begins with the word ALL."
      *>   Expected: COBOL6817 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074NSA.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP ALL "A"
           STOP RUN.
      *>--- test
      *> id: pb5074-stop-decimal-literal-at-85
      *> rules: [FMT-14.9.42.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - 1985 VI.6.24.3 SR3: "If literal-1 is numeric,
      *>   then it must be an unsigned integer." 1.5 is no integer.
      *>   Expected: COBOL6817 at 85 (from 2002 STOP literal is removed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074NSP.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP 1.5
           STOP RUN.
      *>--- test
      *> id: l1c30_stop_run_from_called_program
      *> rules: [GR-14.9.42.4-6]
      *> accept: [85, 2002]
      *> main: yes
      *>---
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
       PROGRAM-ID. L1C30M.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "MAIN-BEFORE".
           PERFORM P1.
           DISPLAY "MAIN-AFTER-PERFORM".
           STOP RUN.
       P1.
           CALL "L1C30O".
           DISPLAY "MAIN-AFTER-CALL".
       END PROGRAM L1C30M.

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
      *>--- test
      *> id: pb5892_status_p_scaled_integer
      *> rules: [SR-14.9.42.3-2]
      *> accept: [2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5892's sibling - the STOP status operand is an
      *> integer data item by its VALUE, not by the spelling of its
      *> PICTURE.
      *>
      *> §2023:14.9.42.3 SR2 (cite.py --check): "Identifier-1 shall
      *> reference an integer data item or a data item with usage
      *> display or usage national." U PIC 99P COMP holds an integer
      *> (the P is an assumed zero to the right: every value of U is
      *> a multiple of 10), so it is admitted; before the fix it was
      *> refused COBOL1704 as neither alternative (it is not usage
      *> display, and its scale is not 0). U is 0, so the run
      *> passes 0 to the operating system (§2023:14.9.42.4 GR5) and
      *> ends normally after the DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5892S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U   PIC 99P COMP VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ADMITTED".
           STOP RUN WITH NORMAL STATUS U.

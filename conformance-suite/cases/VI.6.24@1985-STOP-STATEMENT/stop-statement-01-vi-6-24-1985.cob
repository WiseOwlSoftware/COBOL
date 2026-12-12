      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_24_2
      *> rules: [1985-FMT-VI.6.24.2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.24.2 (THE STOP STATEMENT). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL7558 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "HI".
           STOP X.
      *>--- test
      *> id: w85_l1c30_stop_run_from_called_program
      *> rules: [1985-GR-VI.6.24.4-1]
      *> accept: [85]
      *> main: yes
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
      *>--- test
      *> id: g85_z07
      *> rules: [1985-GR-VI.6.24.4-2]
      *> accept: [85]
      *> main: yes
      *> output-file: {name: G85Z07.DAT, expected: g85_z07.exp}
      *>---
      *> §1985:VI.6.24.4 GR2 - STOP RUN executes an implicit CLOSE
      *> for each file in the open mode, and runs no USE procedure
      *> of those files. First sentence: KEPT-FILE gets three records
      *> and is never closed; G85Z07.DAT must hold all three (24
      *> bytes: fixed-length record sequential, no control
      *> information, docs/conformance/7/DOC-A.1-146.md, one byte a
      *> DISPLAY character, DOC-A.1-31.md). At 85 a lone connector
      *> buffers its records until CLOSE, so no implicit CLOSE leaves
      *> the file empty. Second sentence: one debugging section is a
      *> USE procedure of both files; it runs after each OPEN and
      *> after the explicit CLOSE of SHUT-FILE (§1985:XV.3.2.4 GR2 a;
      *> DEBUG-NAME is the file-name, GR13), and NOT for STOP RUN's
      *> implicit CLOSE of KEPT-FILE: nothing follows BEFORE STOP RUN.
      *> WITH DEBUGGING MODE compiles the section (§1985:XV.2.1.3
      *> GR1); the object time switch is ON by default in WiseOwl
      *> COBOL (RunUnit.DebugMode), so the explicit CLOSE's line shows
      *> the section is live.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Z07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WISEOWL WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEPT-FILE ASSIGN TO "G85Z07.DAT".
           SELECT SHUT-FILE ASSIGN TO "G85Z07S.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  KEPT-FILE
           LABEL RECORDS ARE STANDARD.
       01  KEPT-REC  PIC X(8).
       FD  SHUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  SHUT-REC  PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON KEPT-FILE SHUT-FILE.
       DBG-P.
           DISPLAY "DEBUG " DEBUG-NAME.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT KEPT-FILE.
           OPEN OUTPUT SHUT-FILE.
           MOVE "RECORD-1" TO KEPT-REC.
           WRITE KEPT-REC.
           MOVE "RECORD-2" TO KEPT-REC.
           WRITE KEPT-REC.
           MOVE "RECORD-3" TO KEPT-REC.
           WRITE KEPT-REC.
           MOVE "SHUT-REC" TO SHUT-REC.
           WRITE SHUT-REC.
           CLOSE SHUT-FILE.
           DISPLAY "BEFORE STOP RUN".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_24_4-4
      *> rules: [1985-GR-VI.6.24.4-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VI.6.24.4 GR4 (THE STOP STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPLIT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE".
           STOP "PAUSE".
           DISPLAY "AFTER".
           STOP RUN.
      *>--- test
      *> id: pb5809_stop_symbolic_character
      *> rules: [1985-GR-VI.6.24.4-4, 1985-GR-IV.4.2.2.2.3-L2.3, 1985-GR-IV.4.2.2.2.3-L2.2]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5809 - a symbolic-character is a figurative
      *> constant (§1985:IV.4.2.2.2.3 GR7). By the rule
      *> §1985:IV.4.2.2.2.3 GRL2.3, "A figurative constant may be
      *> used whenever 'literal' appears in a format", and STOP
      *> literal-1 bars only a figurative constant that begins with
      *> the word ALL (§1985:VI.6.24.3 SR1). So
      *> STOP STAR translates, communicates the one character STAR
      *> names to the operator (GRL2.2, §1985:VI.6.24.4 GR4) and
      *> execution continues with the next statement: the program
      *> displays S1 and S2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5809A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS STAR IS 43.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "S1".
           STOP STAR.
           DISPLAY "S2".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_24_3-1
      *> rules: [1985-SR-VI.6.24.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.24.3 SR1 (THE STOP STATEMENT). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6817 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPALL.
       PROCEDURE DIVISION.
       P1.
           STOP ALL "A".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_24_3-2
      *> rules: [1985-SR-VI.6.24.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.24.3 SR2 (THE STOP STATEMENT). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2968 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPT.
       PROCEDURE DIVISION.
       P1.
           STOP RUN DISPLAY "B".
      *>--- test
      *> id: 1985-SR-VI_6_24_3-3
      *> rules: [1985-SR-VI.6.24.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.24.3 SR3 (THE STOP STATEMENT). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6817 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPLIT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP 1.5.
           STOP RUN.

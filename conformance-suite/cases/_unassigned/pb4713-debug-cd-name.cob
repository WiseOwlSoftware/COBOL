      *>--- conformance-case
      *> id: pb4713-debug-cd-name
      *> rules: []
      *> accept: [85]
      *> requires: [communication-facility-removed-2014, use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB4713, PB4759. X3.23-1985 USE FOR DEBUGGING names a cd-name as a debug target (CCVS DB205A writes
      *> USE FOR DEBUGGING ON CM-INQUE CM-OUTQUE; general rule 8 runs its section after the communication
      *> statements, pb4759_debug_cd_name_triggers). CM-IN is declared by the communication description entry
      *> below, so the program is right and compiles; no statement of it names CM-IN, so the section never runs
      *> and the program prints nothing. Why it can fail: a binder that asks only for a data item or a file calls
      *> the declared cd-name 'not defined' (COBOL1639), the program being wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4713DBGCD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T     PIC X(5).
       COMMUNICATION SECTION.
       CD  CM-IN FOR INPUT.
       01  IN-SPECS.
           02  IN-Q PIC X(12).
           02  FILLER PIC X(75).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON CM-IN.
       DBG-BODY.
           DISPLAY DEBUG-NAME.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           STOP RUN.

      *>--- conformance-case
      *> id: pb7028_execution_order_declaratives_85
      *> rules: [1985-GR-IV.6.4.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.6.4.1.3 p1 (cite.py: OK): "Execution
      *> begins with the first statement of the Procedure Division,
      *> excluding declaratives. Statements are then executed in the
      *> order in which they are presented for compilation, except
      *> where the rules indicate some other order."
      *> The Procedure Division opens with a DECLARATIVES part (a USE
      *> procedure for the file F1, never opened) that shows DECL if
      *> it ever runs. After END DECLARATIVES the ordinary part begins
      *> with the paragraph MAIN-P. The sentences are written in an
      *> order that differs from the order of execution: PERFORM P3
      *> transfers to a paragraph that is written later, GO TO P5
      *> skips two paragraphs.
      *> Derivation: execution starts at the first statement of MAIN-P
      *> (the declarative sections are not executed, no input-output
      *> error occurs): A shows. PERFORM P3 executes only the
      *> paragraph P3 and returns (B), then the next statement in the
      *> presented order shows C, GO TO P5 transfers control past P3
      *> and P4, so the skipped DISPLAY and P4's D never run. P5 shows
      *> E and, with no rule for another order, control passes to the
      *> paragraph written next, P6, which shows F, then the STOP RUN
      *> ends the run.
      *> How it can fail: a compiler that begins in the declaratives,
      *> runs P4, or does not pass from P5 to the paragraph written
      *> after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028EXO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb7028exo.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DECL-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       DECL-P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           DISPLAY "A".
           PERFORM P3.
           DISPLAY "C".
           GO TO P5.
           DISPLAY "SKIPPED".
       P3.
           DISPLAY "B".
       P4.
           DISPLAY "D".
       P5.
           DISPLAY "E".
       P6.
           DISPLAY "F".
           STOP RUN.

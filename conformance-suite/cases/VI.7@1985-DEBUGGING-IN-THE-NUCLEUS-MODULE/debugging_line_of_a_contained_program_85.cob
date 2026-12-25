      *>--- conformance-case
      *> id: debugging_line_of_a_contained_program_85
      *> rules: [1985-SR-VI.7.3-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.7.3: "A debugging line is only permitted in the
      *> separately compiled program after the OBJECT-COMPUTER
      *> paragraph." The debugging line stands in the contained program
      *> DBGIN, which has no OBJECT-COMPUTER paragraph; it stands after
      *> that paragraph of the separately compiled program, DBGOUT, so
      *> it is permitted. The WITH DEBUGGING MODE clause of DBGOUT is
      *> the switch "over the debugging lines written in the separately
      *> compiled program" (§1985:VI.7.2), so the line is compiled.
      *> Fails if the paragraph, or the clause, is looked for in the
      *> program that holds the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGOUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OUTER".
           CALL "DBGIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGIN.
       PROCEDURE DIVISION.
       Q1.
      D    DISPLAY "DEBUGGING LINE".
           DISPLAY "INNER".
       Q2.
           EXIT PROGRAM.
       END PROGRAM DBGIN.
       END PROGRAM DBGOUT.

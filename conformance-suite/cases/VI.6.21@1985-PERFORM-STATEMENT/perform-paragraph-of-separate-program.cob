      *>--- conformance-case
      *> id: perform-paragraph-of-separate-program
      *> rules: [1985-GR-VI.6.21.4-13, 2002-SR-14.8.27.2-11,
      *>    2014-SR-14.9.27.2-11, SR-14.9.28.3-12]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the program text shows where the procedure stands"}
      *> control: perform-paragraph-of-separate-program-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR13: "Procedure-name-1 and procedure-name-2
      *> must not name sections or paragraphs in any other program in
      *> the run unit, irrespective of whether or not the other program
      *> contains or is contained within the program which includes the
      *> PERFORM statement." §2023:14.9.28.3 SR12 asks for a procedure
      *> "in the same source element". The two programs stand one after
      *> the other in the source text, and neither contains the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFSEP1.
       PROCEDURE DIVISION.
       MAIN-1.
           CALL "PFSEP2".
           STOP RUN.
       P-OF-FIRST.
           DISPLAY "FIRST".
       END PROGRAM PFSEP1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFSEP2.
       PROCEDURE DIVISION.
       MAIN-2.
<<         PERFORM P-OF-FIRST.
           EXIT PROGRAM.
       P-OF-SECOND.
           DISPLAY "SECOND".
       END PROGRAM PFSEP2.

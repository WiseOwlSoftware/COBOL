      *>--- conformance-case
      *> id: configuration-section-in-an-indirectly-contained-program
      *> rules: [2002-SR-12.2.2-1, 2014-SR-12.3.2-1, SR-12.3.3-1,
      *>    1985-SR-VI.4.2-p3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: configuration-section-in-an-indirectly-contained-program-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.2 p3: "The Configuration Section must not be stated
      *> in a program which is contained directly or indirectly within
      *> another program." (the same in §2002:12.2.2 SR1, §2014:12.3.2
      *> SR1 and §2023:12.3.3 SR1.) INDIR3 is contained in INDIR2, which
      *> INDIR1 contains, so INDIR1 contains it indirectly. The marked
      *> line begins its Configuration Section. Fails if only a program
      *> contained directly is held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDIR1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INDIR2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDIR2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INDIR3".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDIR3.
       ENVIRONMENT DIVISION.
<<     CONFIGURATION SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "THIRD PROGRAM".
       END PROGRAM INDIR3.
       END PROGRAM INDIR2.
       END PROGRAM INDIR1.

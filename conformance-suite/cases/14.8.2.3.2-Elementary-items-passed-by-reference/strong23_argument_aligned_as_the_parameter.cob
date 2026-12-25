      *>--- conformance-case
      *> id: strong23_argument_aligned_as_the_parameter
      *> rules: [GR-14.8.2.3.2-L2.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of strong23-argument-not-aligned: the argument has
      *> the ALIGNED clause as the formal parameter has it.
       PROGRAM-ID. S23ALAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) USAGE BIT ALIGNED VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S23ALBC" AS NESTED USING A
           STOP RUN.
       PROGRAM-ID. S23ALBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(4).
       LINKAGE SECTION.
       01 L PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION USING L.
       P1.
           MOVE L TO E
           DISPLAY "PARAMETER " E
           GOBACK.
       END PROGRAM S23ALBC.
       END PROGRAM S23ALAC.

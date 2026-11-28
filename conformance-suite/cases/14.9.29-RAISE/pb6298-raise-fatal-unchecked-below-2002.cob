*>--- conformance-case
*> id: pb6298-raise-fatal-unchecked-below-2002
*> rules: [GR-14.9.29.4-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6298 (review R1-1) - the below-edition refusal of
      *> pb6298_raise_fatal_unchecked_raises_no_condition: the RAISE
      *> statement (ISO 14.9.29) and exception conditions are ISO/IEC
      *> 1989:2002 introductions, so at COBOL-85 this source does not
      *> describe a program and the compiler refuses the RAISE statement
      *> with COBOL0876.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298R85.
       PROCEDURE DIVISION.
       SUB-P.
           RAISE EXCEPTION EC-BOUND-REF-MOD
           DISPLAY "NEVER COMPILED"
           STOP RUN.

      *>--- conformance-case
      *> id: pb7029-end-program-header-85
      *> rules: [1985-GR-VI.2.4.4-1, 1985-GR-VI.2.4.4-2,
      *>    1985-SR-VI.2.4.3-1, 1985-SR-VI.2.4.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.2.4.4 GR1, "The end program header indicates the end of the specified COBOL source
      *> program", and GR2, the next statement after it, when a COBOL statement, "must be the
      *> Identification Division header of a program to be compiled separately". §1985:VI.2.4.3 SR1,
      *> the program-name "must conform to the rules for forming a user-defined word", and SR2, it
      *> "must be identical to a program-name declared in a preceding PROGRAM-ID paragraph".
      *> The source holds three programs: ENDMAIN, then ENDSUB (which contains ENDINNER). Each ends with
      *> an end program header naming its own PROGRAM-ID, ENDINNER's before ENDSUB's, ENDSUB's before
      *> the header of the program that follows. A program that ran past its header, or was ended by
      *> another's, would show in the order of the lines. Expected, in execution order: ENDMAIN calls
      *> ENDSUB, which calls its contained ENDINNER:
      *>   MAIN-1, SUB-1, INNER, SUB-2, MAIN-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDMAIN.
       PROCEDURE DIVISION.
       M1.
           DISPLAY "MAIN-1".
           CALL "ENDSUB".
           DISPLAY "MAIN-2".
           STOP RUN.
       END PROGRAM ENDMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDSUB.
       PROCEDURE DIVISION.
       S1.
           DISPLAY "SUB-1".
           CALL "ENDINNER".
           DISPLAY "SUB-2".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDINNER.
       PROCEDURE DIVISION.
       I1.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM ENDINNER.
       END PROGRAM ENDSUB.

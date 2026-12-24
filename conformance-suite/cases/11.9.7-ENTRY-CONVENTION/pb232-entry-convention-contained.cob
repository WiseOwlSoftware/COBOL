*>--- conformance-case
*> id: pb232-entry-convention-contained
*> rules: [SR-11.9.7.3-1, 2014-SR-11.9.6.2-1, 2002-SR-11.8.5.2-1]
*> source-format: free
*>---
      *> ISO/IEC 1989:2023 §2023:11.9.7.3 SR1: "The ENTRY-CONVENTION clause may be specified only in a class
      *> definition, a function definition, a function-prototype definition, an interface definition, a program
      *> prototype definition, or a program definition that is not contained within another program." Here it
      *> is written in a CONTAINED program (kb/Work PB232), and §2002:11.8.5.2 SR1 is the same rule. The harness gives a
      *> name the clause accepts, so the placement alone is illegal. WiseOwl COBOL's code is COBOL2385.
      *> Fails if the program is translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56ECCN.
       PROCEDURE DIVISION.
           CALL "W56ECCI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56ECCI.
       OPTIONS.
           ENTRY-CONVENTION IS SUITE-ENTRY-CONVENTION.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHED"
           GOBACK.
       END PROGRAM W56ECCI.
       END PROGRAM W56ECCN.

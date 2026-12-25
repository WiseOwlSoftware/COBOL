      *>--- conformance-case
      *> id: call_convention_cobol_program_address
      *> rules: [GR-7.3.9.3-2, 2014-GR-7.3.8.2-2, GR-8.3.2.2-L5.2,
      *>    2014-GR-8.3.1.1.1-L5.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.9.3 GR2 (§2014:7.3.8.2 GR2): the directive determines
      *> how the program-name of a program-address-identifier is
      *> processed by the compiler. "When COBOL is specified, that
      *> program-name or method-name is treated as a COBOL word that
      *> maps to the externalized name of the method to be invoked or
      *> the program to be called, canceled, or referenced in the
      *> program-address-identifier".
      *> The identifier writes "ccaddr2" and the PROGRAM-ID paragraph
      *> CCADDR2: one COBOL word.
      *> Fails if the letters of the literal are taken as they stand: P
      *> is then NULL.
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF PROGRAM "ccaddr2"
           IF P = NULL
               DISPLAY "NO PROGRAM"
           ELSE
               CALL P
           END-IF
           STOP RUN.
       END PROGRAM CCADDR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCADDR2.
       PROCEDURE DIVISION.
           DISPLAY "IN CCADDR2"
           GOBACK.
       END PROGRAM CCADDR2.

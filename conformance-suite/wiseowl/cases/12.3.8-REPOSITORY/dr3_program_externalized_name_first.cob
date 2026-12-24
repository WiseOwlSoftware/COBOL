      *>--- conformance-case
      *> id: dr3_program_externalized_name_first
      *> rules: [SR-12.3.8.3-14, GR-12.3.8.4-10, DOC-A.1-163,
      *>    2014-SR-12.3.7.2-14, 2014-GR-12.3.7.3-10,
      *>    2002-SR-12.2.7.2-14, 2002-GR-12.2.7.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. Two programs of the compilation group
      *> answer to D3TW: the program-name of D3TW AS "D3TQX"
      *> (§2023:12.3.8.3 SR14's "name of a program definition")
      *> and the externalized name of D3TX AS "D3TW", by which
      *> §2023:12.3.8.4 GR10 a) takes the details (NOTE 1: the
      *> externalized name is the word, for a specifier without
      *> AS). The standard does not rank them. Determination D-R3
      *> step 3 (docs/conformance/3/D-R3.md) takes the
      *> externalized name, warns with COBOL2969, and leaves the
      *> other program to a specifier with its literal.
      *>
      *> DERIVATION.
      *>
      *>   EXTERNALIZED  CALL D3TW runs D3TX.
      *>   WORD          D3TQ AS "D3TQX" is the program D3TW.
      *>   EXTERNALIZED  the contained program inherits D3TW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TST.
       PROCEDURE DIVISION.
           CALL "D3TM"
           STOP RUN.
       END PROGRAM D3TST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TW AS "D3TQX".
       PROCEDURE DIVISION.
           DISPLAY "WORD".
           GOBACK.
       END PROGRAM D3TW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TX AS "D3TW".
       PROCEDURE DIVISION.
           DISPLAY "EXTERNALIZED".
           GOBACK.
       END PROGRAM D3TX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM D3TW
           PROGRAM D3TQ AS "D3TQX".
       PROCEDURE DIVISION.
           CALL D3TW
           CALL D3TQ
           CALL "D3TIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3TIN.
       PROCEDURE DIVISION.
           CALL D3TW
           GOBACK.
       END PROGRAM D3TIN.
       END PROGRAM D3TM.

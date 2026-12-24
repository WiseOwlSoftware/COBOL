      *>--- conformance-case
      *> id: dr3_program_word_in_repository
      *> rules: [SR-12.3.8.3-14, GR-12.3.8.4-10, DOC-A.1-163,
      *>    2014-SR-12.3.7.2-14, 2014-GR-12.3.7.3-10,
      *>    2002-SR-12.2.7.2-14, 2002-GR-12.2.7.3-10]
      *> accept: {from: 2002}
      *> files: [dr3_program_lib.cbl,
      *>    dr3_program_prototype_lib.cbl]
      *> build: ["dr3_program_lib.cbl > D3RDX",
      *>    "dr3_program_prototype_lib.cbl > D3RPL", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. The program twin of
      *> pb2103_function_word_in_repository: a PROGRAM specifier
      *> without AS whose word is the program-name of a program of
      *> the external repository that is declared with AS.
      *> §2023:12.3.8.3 SR14 (§2014:12.3.7.2, §2002:12.2.7.2)
      *> admits "the name of a program for which information
      *> exists in the external repository", and §2023:11.10.4 GR1
      *> makes program-name-1 the name of the program declared.
      *> The repository records the word beside the externalized
      *> name, and determination D-R3 step 2
      *> (docs/conformance/3/D-R3.md) takes it when no program is
      *> externalized so.
      *>
      *> DERIVATION.
      *>
      *>   LIB N=008  D3RDW is the library's definition D3RDW AS
      *>              "D3RDX", which adds 7 to 1.
      *>   PROTO      D3RPW is the prototype D3RPW AS "D3RPX" that
      *>              the second library publishes; the program
      *>              externalized D3RPX is D3RPE of this group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3RM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM D3RDW
           PROGRAM D3RPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
           CALL D3RDW USING N
           DISPLAY "N=" N
           CALL D3RPW
           STOP RUN.
       END PROGRAM D3RM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3RPE AS "D3RPX".
       PROCEDURE DIVISION.
           DISPLAY "PROTO".
           GOBACK.
       END PROGRAM D3RPE.

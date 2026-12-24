      *>--- conformance-case
      *> id: dr3_program_named_by_its_word
      *> rules: [SR-12.3.8.3-14, GR-12.3.8.4-10, DOC-A.1-163,
      *>    2014-SR-12.3.7.2-14, 2014-GR-12.3.7.3-10,
      *>    2002-SR-12.2.7.2-14, 2002-GR-12.2.7.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. A PROGRAM specifier without AS names a
      *> program of the compilation group that is declared with
      *> AS, by its word alone. §2002:12.2.7.2 SR14
      *> (§2014:12.3.7.2 SR14, §2023:12.3.8.3 SR14) makes it
      *> legal: program-prototype-name-1 may be "the name of a
      *> program prototype specified in this compilation group" or
      *> "the name of a program definition specified previously in
      *> this compilation group". GR10 takes the details by the
      *> externalized name and finds none for the word, so which
      *> program the specifier names is WiseOwl COBOL's
      *> determination D-R3, step 2 (docs/conformance/3/D-R3.md),
      *> the rule of the function twin
      *> dr3_function_named_by_its_word: the definition of that
      *> word specified before the paragraph, else the prototype.
      *>
      *> DERIVATION.
      *>
      *>   PROTO1 N=002  D3PPW is the prototype D3PPW AS "D3PPX", so
      *>                 the program externalized D3PPX runs: D3PPE,
      *>                 which counts its calls and adds 1.
      *>   DEF    N=007  D3PDW is the definition D3PDW AS "D3PDX": +5.
      *>   PROTO2 N=008  ADDRESS OF PROGRAM D3PPW is the same program.
      *>   PROTO1 N=009  CANCEL D3PPW cancelled it: its count restarts.
      *>   [  ABCD]      CALL data-name activates D3PJX, a program for
      *>                 which there is a program-specifier (14.2.3
      *>                 GR9), so the X(4) argument is moved to the
      *>                 X(6) JUSTIFIED RIGHT formal, not passed as it
      *>                 is stored.
      *>   PROTO2 N=101  the contained program inherits the specifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PJW AS "D3PJX" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING L.
       END PROGRAM D3PJW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PPW AS "D3PPX" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
       END PROGRAM D3PPW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PST.
       PROCEDURE DIVISION.
           CALL "D3PPM"
           STOP RUN.
       END PROGRAM D3PST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PDW AS "D3PDX".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
           ADD 5 TO N
           DISPLAY "DEF"
           GOBACK.
       END PROGRAM D3PDW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM D3PPW
           PROGRAM D3PJW
           PROGRAM D3PDW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 1.
       01 A4 PIC X(4) VALUE "ABCD".
       01 D-NAME PIC X(5) VALUE "D3PJX".
       01 PT TYPEDEF USAGE PROGRAM-POINTER TO D3PPW.
       01 P TYPE PT.
       PROCEDURE DIVISION.
           CALL D3PPW USING N
           DISPLAY "N=" N
           CALL D3PDW USING N
           DISPLAY "N=" N
           SET P TO ADDRESS OF PROGRAM D3PPW
           CALL P USING N
           DISPLAY "N=" N
           CANCEL D3PPW
           CANCEL D3PDW
           CALL D3PPW USING N
           DISPLAY "N=" N
           CALL D-NAME USING BY CONTENT A4
           CALL "D3PIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 100.
       PROCEDURE DIVISION.
           CALL D3PPW USING N
           DISPLAY "N=" N
           GOBACK.
       END PROGRAM D3PIN.
       END PROGRAM D3PPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PPE AS "D3PPX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
           ADD 1 TO C
           DISPLAY "PROTO" C
           ADD 1 TO N
           GOBACK.
       END PROGRAM D3PPE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3PJE AS "D3PJX".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING L.
           DISPLAY "[" L "]"
           GOBACK.
       END PROGRAM D3PJE.

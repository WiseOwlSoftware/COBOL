      *>--- conformance-case
      *> id: dr3_function_named_by_its_word
      *> rules: [SR-12.3.8.3-10, GR-12.3.8.4-11, DOC-A.1-163,
      *>    2014-SR-12.3.7.2-10, 2014-GR-12.3.7.3-11,
      *>    2002-SR-12.2.7.2-10, 2002-GR-12.2.7.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A FUNCTION specifier without AS names a function of the
      *> compilation group that is declared with AS, by its word alone.
      *> §2002:12.2.7.2 SR10 (§2014:12.3.7.2 SR10, §2023:12.3.8.3 SR10)
      *> makes it legal: function-prototype-name-1 may be "the name of a
      *> function prototype specified in this compilation group" or
      *> "the name of a function definition specified previously in
      *> this compilation group". GR11 takes the details by the
      *> externalized name and finds none for the word, so which
      *> function the specifier names is WiseOwl COBOL's determination
      *> D-R3, step 2 (docs/conformance/3/D-R3.md): the definition of
      *> that word specified before the paragraph, else the prototype.
      *>
      *> DERIVATION.
      *>   P=042   DR3PW names the prototype DR3PW AS "DR3PX", so the
      *>           function externalized DR3PX runs: the definition
      *>           DR3PV, which doubles 21.
      *>   D=1989  DR3DW names the definition DR3DW AS "DR3DX", which
      *>           returns 1989.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DR3PW AS "DR3PX" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(3).
       01 ARG-OUT PIC 9(3).
       PROCEDURE DIVISION USING ARG-IN RETURNING ARG-OUT.
       END FUNCTION DR3PW.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DR3PV AS "DR3PX".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(3).
       01 ARG-OUT PIC 9(3).
       PROCEDURE DIVISION USING ARG-IN RETURNING ARG-OUT.
           COMPUTE ARG-OUT = ARG-IN * 2
           GOBACK.
       END FUNCTION DR3PV.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DR3DW AS "DR3DX".
       DATA DIVISION.
       LINKAGE SECTION.
       01 FN-RESULT PIC 9(4).
       PROCEDURE DIVISION RETURNING FN-RESULT.
           MOVE 1989 TO FN-RESULT
           GOBACK.
       END FUNCTION DR3DW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DR3FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DR3PW
           FUNCTION DR3DW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-IN  PIC 9(3) VALUE 21.
       01 W-P   PIC 9(3) VALUE ZERO.
       01 W-D   PIC 9(4) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION DR3PW(W-IN) TO W-P
           DISPLAY "P=" W-P
           MOVE FUNCTION DR3DW TO W-D
           DISPLAY "D=" W-D
           STOP RUN.
       END PROGRAM DR3FM.

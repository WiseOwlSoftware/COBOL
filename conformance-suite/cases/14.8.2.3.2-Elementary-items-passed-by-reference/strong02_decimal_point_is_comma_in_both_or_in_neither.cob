      *>--- conformance-case
      *> id: strong02_decimal_point_is_comma_in_both_or_in_neither
      *> rules: [2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.2.2-L2.2,
      *>    2014-SR-14.8.2.2-L2.2, 2002-SR-14.7.2.2-L2.3,
      *>    2014-SR-14.8.2.2-L2.3, GR-14.8.2.3.2-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2, GR-14.8.3.3-L2.2,
      *>    GR-14.8.3.3-L2.3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.2.1 SR2 b) for arguments and §2014:14.8.2.2
      *> (§2002:14.7.2.2) for returning items: "Period picture symbols
      *> match if and only if the DECIMAL-POINT IS COMMA clause is in
      *> effect for both the activating and the activated runtime
      *> elements or for neither of them." The same sentence follows
      *> for comma picture symbols.
      *> S02DPN and the programs it contains have no such clause.
      *> S02DPB has it, and so have the programs it contains
      *> (§2002:12.2, the environment division of the containing
      *> program). Each picture has a period and a comma. A compiler
      *> that lets one of the symbols match in one case only refuses
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S02DPNR" AS NESTED RETURNING R
           DISPLAY "NEITHER RETURNED " R
           CALL "S02DPNU" AS NESTED USING R
           CALL "S02DPB"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DPNR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC Z,ZZ9.99.
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE 1234.5 TO L
           GOBACK.
       END PROGRAM S02DPNR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DPNU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC Z,ZZ9.99.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY "NEITHER PASSED " L
           GOBACK.
       END PROGRAM S02DPNU.
       END PROGRAM S02DPN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DPB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z.ZZ9,99.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S02DPBR" AS NESTED RETURNING R
           DISPLAY "BOTH RETURNED " R
           CALL "S02DPBU" AS NESTED USING R
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DPBR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC Z.ZZ9,99.
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE 1234,5 TO L
           GOBACK.
       END PROGRAM S02DPBR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DPBU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC Z.ZZ9,99.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY "BOTH PASSED " L
           GOBACK.
       END PROGRAM S02DPBU.
       END PROGRAM S02DPB.

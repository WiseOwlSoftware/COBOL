      *>--- conformance-case
      *> id: numeric_content_argument_and_index_parameter
      *> rules: [2014-GR-9.3.6-L3.4, GR-9.3.6-L3.4]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:9.3.6, for a parameter passed by content: "if the
      *> parameter in the invoked method is class index, object, or
      *> pointer, may be a receiving data item in a SET statement with
      *> the parameter of the invocation as a sending data item".
      *> §2014:9.3.6 has the same rule. An index data item receives an
      *> index-name or another data item of class index and no numeric
      *> item (§2023:14.9.39.3 SR2, SR3).
      *> The class NCIC inherits NCIA and NCIB in this order. The
      *> parameter of NCIA's method M is an index data item, that of
      *> NCIB's M is PIC 9(4). N is PIC 9(3), so neither is an exact
      *> match. NCIA's M does not match N, and NCIB's M does, for a
      *> MOVE statement could store N: NCIB's is bound. For D, an index
      *> data item, NCIA's M is bound.
      *> Fails if an index parameter is taken for an integer: NCIA's M
      *> is then the first that matches N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NCIMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NCIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE NCIC.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY X.
       01 D USAGE INDEX.
       01 N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE NCIC "NEW" RETURNING O
           SET X TO 2
           SET D TO X
           DISPLAY "NUMERIC ITEM"
           INVOKE O "M" USING BY CONTENT N
           DISPLAY "INDEX DATA ITEM"
           INVOKE O "M" USING BY CONTENT D
           STOP RUN.
       END PROGRAM NCIMAIN.
       IDENTIFICATION DIVISION.
       CLASS-ID. NCIA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE INDEX.
       PROCEDURE DIVISION USING P.
           DISPLAY "THE INDEX PARAMETER".
       END METHOD M.
       END OBJECT.
       END CLASS NCIA.
       IDENTIFICATION DIVISION.
       CLASS-ID. NCIB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "THE NUMERIC PARAMETER " P (1:4).
       END METHOD M.
       END OBJECT.
       END CLASS NCIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. NCIC INHERITS FROM NCIA NCIB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS NCIA
           CLASS NCIB.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS NCIC.

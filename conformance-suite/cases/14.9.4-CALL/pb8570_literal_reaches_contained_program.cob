      *>--- conformance-case
      *> id: pb8570_literal_reaches_contained_program
      *> rules: [GR-14.9.4.4-3, 2014-GR-14.9.4.3-3,
      *>    2002-GR-14.8.4.3-3, GR-8.3.2.2-L2.1, FMT-14.9.4.2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> kb/Work PB8570: a literal written beside a program-prototype-
      *> name names the program that is called, and the conformance
      *> rules are asked of that program. 14.9.4.4 GR3 b): "If
      *> identifier-1 references an alphanumeric or national data item
      *> or literal-1 is specified, the value of literal-1 or the
      *> content of the data item referenced by identifier-1 is the
      *> program-name of the program being called", located by the
      *> scope of program-names (8.4.6.3), where SR1 gives the caller
      *> its contained program. GR3 d): when 14.8.2 is violated and EC-
      *> PROGRAM-ARG-MISMATCH is checked in both elements, "the program
      *> call is not successful" and ON EXCEPTION runs (GR3 h). The
      *> same rules: 2014 14.9.4.3 GR3; 2002 14.8.4.3 GR3.
      *>
      *> DERIVATION. "SUBX" is the contained program, not the outermost
      *> SUBX that LOCX names. Its formal parameter has 5 characters
      *> and the argument passed by reference 3, so 14.8.2.3.2 is
      *> violated and it is not called: MISMATCH. LOCX alone calls the
      *> outermost program, whose formal parameter has 3: OUTER ABC.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOTX.
       PROCEDURE DIVISION.
           CALL "MAINP".
           STOP RUN.
       END PROGRAM BOOTX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       PROCEDURE DIVISION USING A.
           DISPLAY "OUTER " A.
           GOBACK.
       END PROGRAM SUBX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM LOCX AS "SUBX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBX" AS LOCX USING N
              ON EXCEPTION DISPLAY "MISMATCH"
           END-CALL.
           CALL LOCX USING N
              ON EXCEPTION DISPLAY "WRONG"
           END-CALL.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(5).
       PROCEDURE DIVISION USING A.
           DISPLAY "INNER " A.
           GOBACK.
       END PROGRAM SUBX.
       END PROGRAM MAINP.

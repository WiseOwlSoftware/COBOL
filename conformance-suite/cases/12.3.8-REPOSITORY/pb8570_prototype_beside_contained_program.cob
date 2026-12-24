      *>--- conformance-case
      *> id: pb8570_prototype_beside_contained_program
      *> rules: [GR-12.3.8.4-10, 2014-GR-12.3.7.3-10,
      *>    2002-GR-12.2.7.3-10, GR-14.9.5.4-1,
      *>    2014-GR-14.9.5.3-1, 2002-GR-14.8.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8570: a program-prototype-name in a CALL or a CANCEL
      *> names the outermost program of its externalized name, never a
      *> program contained in the caller that has the same name.
      *> 12.3.8.4 GR10 a): "if the externalized name of the program
      *> prototype is the externalized name of a program definition
      *> specified previously in the same compilation group, the
      *> details are taken from that program definition, which is the
      *> program that will be called". 8.3.2.2 externalizes the
      *> "program-names of outermost programs", so the contained
      *> program SUBX has no externalized name (the same rules: 2014
      *> 12.3.7.3 GR10 and 8.3.1.1.1; 2002 12.2.7.3 GR10 and
      *> 8.3.1.1.1). 14.9.5.4 GR1 c): a CANCEL identifies its program
      *> by program-prototype-name-1 too. A literal is a program-name,
      *> whose scope puts the contained program of the caller first
      *> (8.4.6.3 SR1).
      *>
      *> DERIVATION. Each program counts its calls since its initial
      *> state. LOCX twice: OUTER 1, 2. "SUBX" twice and AS NESTED:
      *> INNER 1, 2, 3. CANCEL LOCX makes the outermost program initial
      *> and leaves the contained one alone: OUTER 1, INNER 4. CANCEL
      *> "SUBX" is the reverse: OUTER 2, INNER 1. The address of LOCX
      *> is the outermost program's (8.4.3.13.4 GR2): OUTER 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOTX.
       PROCEDURE DIVISION.
           CALL "MAINP".
           STOP RUN.
       END PROGRAM BOOTX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBQ AS "SUBX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO K.
           DISPLAY "OUTER " K.
           GOBACK.
       END PROGRAM SUBQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM LOCX AS "SUBX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       P1.
           CALL LOCX.
           CALL LOCX.
           CALL "SUBX".
           CALL "SUBX".
           CALL "SUBX" AS NESTED.
           CANCEL LOCX.
           CALL LOCX.
           CALL "SUBX".
           CANCEL "SUBX".
           CALL LOCX.
           CALL "SUBX".
           SET PP TO ADDRESS OF PROGRAM LOCX.
           CALL PP.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO K.
           DISPLAY "INNER " K.
           GOBACK.
       END PROGRAM SUBX.
       END PROGRAM MAINP.

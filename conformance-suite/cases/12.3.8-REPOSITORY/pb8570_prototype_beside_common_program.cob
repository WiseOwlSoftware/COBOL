      *>--- conformance-case
      *> id: pb8570_prototype_beside_common_program
      *> rules: [GR-12.3.8.4-10, 2014-GR-12.3.7.3-10,
      *>    2002-GR-12.2.7.3-10, GR-14.9.5.4-1,
      *>    2014-GR-14.9.5.3-1, 2002-GR-14.8.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8570: a program-prototype-name that a contained
      *> program inherits names the outermost program of its
      *> externalized name, never a COMMON program of the same name
      *> that the contained program may reference. 12.3.8.4 GR10 a)
      *> (2014 12.3.7.3 GR10; 2002 12.2.7.3 GR10): the definition of
      *> that externalized name "is the program that will be called".
      *> 8.4.6.3 SR2 gives the literal "SUBX", a program-name, the
      *> COMMON program.
      *>
      *> DERIVATION. SIBP calls SUBX, the prototype: OUTER 1; "SUBX":
      *> COMMON 1. CANCEL SUBX (14.9.5.4 GR1 c) makes the outermost
      *> program initial only: OUTER 1, COMMON 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOTX.
       PROCEDURE DIVISION.
           CALL "MAINP".
           STOP RUN.
       END PROGRAM BOOTX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO K.
           DISPLAY "OUTER " K.
           GOBACK.
       END PROGRAM SUBX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBX.
       PROCEDURE DIVISION.
       P1.
           CALL "SIBP".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBP.
       PROCEDURE DIVISION.
       P1.
           CALL SUBX.
           CALL "SUBX".
           CANCEL SUBX.
           CALL SUBX.
           CALL "SUBX".
           GOBACK.
       END PROGRAM SIBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX IS COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO K.
           DISPLAY "COMMON " K.
           GOBACK.
       END PROGRAM SUBX.
       END PROGRAM MAINP.

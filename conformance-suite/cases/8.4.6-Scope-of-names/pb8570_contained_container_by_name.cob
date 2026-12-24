      *>--- conformance-case
      *> id: pb8570_contained_container_by_name
      *> rules: [SR-8.4.6.8-p1, 2014-SR-8.4.5.7-p1,
      *>    2002-SR-8.4.5.7-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8570: a program may name the program that contains
      *> it as a program-prototype-name, where that program is itself
      *> contained. 8.4.6.8 (2014 and 2002 8.4.5.7): a program-
      *> prototype-name referenced within a source element is "either
      *> the program-name of a containing program definition or a
      *> program-prototype-name declared in the REPOSITORY paragraph".
      *> The containing definition is the program called, not an
      *> outermost program of the same name.
      *>
      *> DERIVATION. MAINP contains the RECURSIVE program MIDP, which
      *> contains INNP. MIDP counts its activations in working-storage,
      *> one static copy for a recursive program: MIDDLE 1, then INNP
      *> calls MIDP again: MIDDLE 2, and control returns to INNP: INNER
      *> DONE. The outermost MIDP is not called.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOTX.
       PROCEDURE DIVISION.
           CALL "MAINP".
           STOP RUN.
       END PROGRAM BOOTX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           DISPLAY "OUTER MIDP".
           GOBACK.
       END PROGRAM MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       P1.
           CALL "MIDP".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO K.
           DISPLAY "MIDDLE " K.
           IF K = 1 CALL "INNP" END-IF.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       PROCEDURE DIVISION.
       P1.
           CALL MIDP.
           DISPLAY "INNER DONE".
           GOBACK.
       END PROGRAM INNP.
       END PROGRAM MIDP.
       END PROGRAM MAINP.

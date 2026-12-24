      *>--- conformance-case
      *> id: pb8571_address_of_outermost_container
      *> rules: [SR-8.4.3.13.3-3, GR-8.4.3.13.4-2, SR-8.4.6.8-p1,
      *>    2014-SR-8.4.2.13.2-3, 2014-GR-8.4.2.13.3-2,
      *>    2014-SR-8.4.5.7-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8571. A program may name the program that contains it
      *> as a program-prototype-name (§2023:8.4.6.8; 2014 and 2002
      *> 8.4.5.7). "For a COBOL program, the address is that of the
      *> outermost program identified by the externalized program-name
      *> in its PROGRAM-ID paragraph" (§2023:8.4.3.13.4 GR2), so the
      *> name of a container that is outermost gives its address, and
      *> the literal "MIDP" the address of the outermost MIDP even where
      *> a contained MIDP contains the statement.
      *>
      *> DERIVATION. OUTP, outermost, externalized as OUTX and
      *> recursive, counts its activations in one static copy: OUTER 1.
      *> It calls INNP, which calls OUTP again through its address:
      *> OUTER 2, INNER DONE. OUTP then calls the MIDP it contains,
      *> whose INMP calls the outermost MIDP through the address the
      *> literal gives: OUTERMOST MIDP, MIDDLE DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOTY.
       PROCEDURE DIVISION.
           CALL "OUTX".
           STOP RUN.
       END PROGRAM BOOTY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP AS "OUTX" IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO N.
           DISPLAY "OUTER " N.
           IF N = 1
               CALL "INNP"
               CALL "MIDP"
           END-IF.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM OUTP.
           CALL PP.
           DISPLAY "INNER DONE".
           GOBACK.
       END PROGRAM INNP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           CALL "INMP".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "MIDP".
           CALL PP.
           DISPLAY "MIDDLE DONE".
           GOBACK.
       END PROGRAM INMP.
       END PROGRAM MIDP.
       END PROGRAM OUTP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           DISPLAY "OUTERMOST MIDP".
           GOBACK.
       END PROGRAM MIDP.

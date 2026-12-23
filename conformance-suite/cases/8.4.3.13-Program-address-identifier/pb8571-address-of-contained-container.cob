      *>--- conformance-case
      *> id: pb8571-address-of-contained-container
      *> rules: [SR-8.4.3.13.3-3, GR-8.4.3.13.4-2, SR-8.4.6.8-p1,
      *>    2014-SR-8.4.2.13.2-3, 2014-GR-8.4.2.13.3-2,
      *>    2014-SR-8.4.5.7-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8571. In INNP the word MIDP is the program-name of the
      *> containing program definition (§2023:8.4.6.8; 2014 and 2002
      *> 8.4.5.7). That program is contained in MAINP, and the address
      *> of a COBOL program "is that of the outermost program
      *> identified by the externalized program-name" (§2023:8.4.3.13.4
      *> GR2), so it has none. The outermost MIDP is another program,
      *> which this source element does not name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "MIDP".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP IS RECURSIVE.
       PROCEDURE DIVISION.
           CALL "INNP".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM MIDP.
           CALL PP.
           GOBACK.
       END PROGRAM INNP.
       END PROGRAM MIDP.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           DISPLAY "OUTERMOST MIDP".
           GOBACK.
       END PROGRAM MIDP.

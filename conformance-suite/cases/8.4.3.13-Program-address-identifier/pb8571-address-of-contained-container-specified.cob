      *>--- conformance-case
      *> id: pb8571-address-of-contained-container-specified
      *> rules: [SR-8.4.3.13.3-3, GR-8.4.3.13.4-2, SR-8.4.6.8-p1,
      *>    2014-SR-8.4.2.13.2-3, 2014-GR-8.4.2.13.3-2,
      *>    2014-SR-8.4.5.7-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8571. The REPOSITORY paragraph of the outermost
      *> program specifies the outermost MIDP. In INNP that word is
      *> also the program-name of a containing program definition
      *> (§2023:8.4.6.8), and then references to it "are to the named
      *> program definition and this program-specifier is ignored"
      *> (§2023:12.3.8.3 SR15; only an outermost program has a
      *> REPOSITORY paragraph, §2023:12.3.3 SR1, so a containing program is
      *> one that contains the reference). MIDP is therefore the program
      *> contained in MAINP, which has no address (§2023:8.4.3.13.4 GR2:
      *> "the address is that of the outermost program").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
           DISPLAY "OUTERMOST MIDP".
           GOBACK.
       END PROGRAM MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM MIDP.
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

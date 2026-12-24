      *>--- conformance-case
      *> id: pb8570_program_details_crossed_names
      *> rules: [GR-12.3.8.4-10, 2014-GR-12.3.7.3-10,
      *>    2002-GR-12.2.7.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8570: the program called through a program-prototype
      *> and its details both come from the definition with its
      *> externalized name, where another program has that name as its
      *> program-name. 12.3.8.4 GR10 a) (2014 12.3.7.3 GR10; 2002
      *> 12.2.7.3 GR10): "the details are taken from that program
      *> definition, which is the program that will be called". NOTE 1:
      *> without the AS phrase "the externalized name is program-
      *> prototype-name-1".
      *>
      *> DERIVATION. ADD1 is externalized "ADD2" and takes A BY VALUE;
      *> ADD2 is externalized "ADD1" and takes A BY REFERENCE; each
      *> sets A to zero. CALL ADD1 names the program externalized
      *> "ADD1", which is ADD2: 1 + 200, and N, passed by reference
      *> (14.9.4.4 GR9 a), is 0. CALL ADD2 names ADD1: 1 + 100, and N,
      *> passed by value (GR9 b), stays 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOTX.
       PROCEDURE DIVISION.
           CALL "MAINP".
           STOP RUN.
       END PROGRAM BOOTX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADD1 AS "ADD2".
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           COMPUTE R = A + 100.
           MOVE 0 TO A.
           GOBACK.
       END PROGRAM ADD1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADD2 AS "ADD1".
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A RETURNING R.
           COMPUTE R = A + 200.
           MOVE 0 TO A.
           GOBACK.
       END PROGRAM ADD2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ADD1
           PROGRAM ADD2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO N.
           CALL ADD1 USING N RETURNING R.
           DISPLAY R " " N.
           MOVE 1 TO N.
           CALL ADD2 USING N RETURNING R.
           DISPLAY R " " N.
           STOP RUN.
       END PROGRAM MAINP.

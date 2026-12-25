      *>--- conformance-case
      *> id: program-address-zero-length-national-literal-control
      *> rules: [2014-SR-8.4.2.13.2-2, SR-8.4.3.13.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of program-address-zero-length-national-literal:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADNZM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PP TO ADDRESS OF PROGRAM N"PADNZS"
           CALL PP
           STOP RUN.
       END PROGRAM PADNZM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADNZS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM PADNZS.

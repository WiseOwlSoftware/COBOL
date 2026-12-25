      *>--- conformance-case
      *> id: 2014-SR-8_4_2_13_2-2
      *> rules: [2014-SR-8.4.2.13.2-2, SR-8.4.3.13.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.13.2 SR2, the same in §2023:8.4.3.13.3 SR2:
      *> "Literal-1 shall be an alphanumeric or national literal whose
      *> length is not zero." A national literal names PSR2LSUB, which
      *> the CALL of the pointer then activates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PP TO ADDRESS OF PROGRAM N"PSR2LSUB"
           IF PP = NULL DISPLAY "NULL"
           ELSE CALL PP.
           STOP RUN.
       END PROGRAM PSR2L.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2LSUB.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "IN SUB".
           GOBACK.
       END PROGRAM PSR2LSUB.

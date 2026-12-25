      *>--- conformance-case
      *> id: SR-8_4_6_4-p5
      *> rules: [SR-8.4.6.4-p5, GR-8.3.2.2.17-p1, SR-8.4.6.4-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.4. An interface-name declared in the containing
      *> REPOSITORY is usable in a contained program. An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds.
      *> Fails if the interface-name that the containing program
      *> declares is unknown in the contained one.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IX.
       END INTERFACE IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IX.
       PROCEDURE DIVISION.
           CALL "INN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IX.
       PROCEDURE DIVISION.
           SET O TO NULL.
           IF O = NULL DISPLAY "null" END-IF.
           EXIT PROGRAM.
       END PROGRAM INN.
       END PROGRAM OU.

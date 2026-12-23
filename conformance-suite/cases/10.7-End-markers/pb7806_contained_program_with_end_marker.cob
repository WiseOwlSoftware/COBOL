      *>--- conformance-case
      *> id: pb7806_contained_program_with_end_marker
      *> rules: [SR-10.7.3-1, 2002-SR-10.6.2-1, 2014-SR-10.7.2-1,
      *>    1985-GR-X.2.5.4-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO SR1 of the end markers (2002 10.6.2, 2014 10.7.2, 2023
      *> 10.7.3; 1985 X.2.5.4 GR1): the containing and the contained
      *> program each have their end marker, the contained one first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806P.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7806Q".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806Q.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INNER".
       LAST-PARA.
           EXIT PROGRAM.
       END PROGRAM PB7806Q.
       END PROGRAM PB7806P.

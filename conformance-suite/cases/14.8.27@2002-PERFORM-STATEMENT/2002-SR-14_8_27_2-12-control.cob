      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-12-control
      *> rules: [2002-SR-14.8.27.2-12, 2014-SR-14.9.27.2-12,
      *>    SR-14.9.28.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_8_27_2-12: the same program with
      *> procedure-name-2 a paragraph of the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNERP".
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       I-MAIN.
           PERFORM I-P1 THRU I-P2.
           EXIT PROGRAM.
       I-P1.
           DISPLAY "I-P1".
       I-P2.
           DISPLAY "I-P2".
       END PROGRAM INNERP.
       END PROGRAM OUTERP.

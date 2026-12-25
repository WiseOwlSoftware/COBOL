      *>--- conformance-case
      *> id: SR-8_4_6_1-p2
      *> rules: [SR-8.4.6.1-p2, 2014-SR-8.4.5-p3, 2002-SR-8.4.5-p3]
      *> accept: {from: 2002}
      *> libraries: {MYLIB: [MSG.cpy]}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1: a text-name and a library-name are referenced
      *> throughout the compilation group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY MSG OF MYLIB.
       PROCEDURE DIVISION.
       M.
           DISPLAY "A " MSG.
           CALL "TXB1".
           CALL "TXC1".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY MSG OF MYLIB.
       PROCEDURE DIVISION.
       M.
           DISPLAY "C " MSG.
           EXIT PROGRAM.
       END PROGRAM TXC1.
       END PROGRAM TXA1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY MSG OF MYLIB.
       PROCEDURE DIVISION.
       M.
           DISPLAY "B " MSG.
           EXIT PROGRAM.
       END PROGRAM TXB1.

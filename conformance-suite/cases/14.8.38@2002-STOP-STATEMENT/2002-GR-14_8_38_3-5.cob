      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-5
      *> rules: [2002-FMT-14.8.38.1, 2014-FMT-14.9.38.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.38.1, the STOP statement with the NORMAL phrase and
      *> a STATUS phrase whose operand is an identifier. The program
      *> compiles, and the statement ends the run unit: the paragraph
      *> after it does not run. A compiler that refuses the phrases, or
      *> that goes on, fails. The later text has the same format:
      *> §2014:14.9.38.1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE STOP"
           STOP RUN WITH NORMAL STATUS WS-CODE.
       NEXT-PARA.
           DISPLAY "AFTER STOP"
           STOP RUN.

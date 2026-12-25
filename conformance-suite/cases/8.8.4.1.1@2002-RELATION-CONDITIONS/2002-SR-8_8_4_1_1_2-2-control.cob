      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_2-2-control
      *> rules: [2002-SR-8.8.4.1.1.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_8_4_1_1_2-2:
      *> the same program with the violation removed.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RELTEST-C.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 PTR USAGE POINTER.
000600 01 NUM PIC 9 VALUE 0.
000700 PROCEDURE DIVISION.
           IF PTR = NULL
000900         DISPLAY "EQUAL"
001000     END-IF
001100     STOP RUN.

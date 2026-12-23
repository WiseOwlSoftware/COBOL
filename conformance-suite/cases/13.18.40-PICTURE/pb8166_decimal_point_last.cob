      *>--- conformance-case
      *> id: pb8166_decimal_point_last
      *> rules: [SR-13.18.40.3-7, 2014-SR-13.18.40.2-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB8166. The control of pb8166-decimal-point-twice-last:
      *> one '.', the last symbol, then the separator period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8166DL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9..
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.

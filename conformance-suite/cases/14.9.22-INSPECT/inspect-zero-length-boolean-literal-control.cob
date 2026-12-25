      *>--- conformance-case
      *> id: inspect-zero-length-boolean-literal-control
      *> rules: [SR-14.9.22.3-3, 2014-SR-14.9.21.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of inspect-zero-length-boolean-literal:
      *> literal-1 has one character, which X holds once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPZLB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 1(5) VALUE B"00100".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT X TALLYING N FOR ALL B"1"
           IF N = 1
               DISPLAY "N=1"
           END-IF
           STOP RUN.

*>--- conformance-case
*> id: pb145_round_prohib
*> rules: [GR-8.8.1.5.2-1, SR-8.10-T3.6,
*>    2014-GR-8.8.1.5.1-1, 2014-GR-11.9.9.2-4, 2014-GR-8.8.1.5.1-p3,
*>    2014-FMT-11.9.9.1, 2014-GR-8.8.1.5.1-3,
*>    DOC-A.3-10, 2014-SR-8.10-T1.54]
*> accept: {from: 2014}
*> requires: [A.3-1, A.3-3, A.3-10, A.3-46]
*> source-format: free
*>---
      >>TURN EC-SIZE-TRUNCATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB145RP.
      *> kb/Work PB145 - INTERMEDIATE ROUNDING IS PROHIBITED: an inexact
      *> 34-digit reduction raises 11.9.11.2 r3d's EC-SIZE-TRUNCATION.
      *> A value below the range is in 2014-GR-8_8_1_5_1-p2, under a
      *> rounding that does not make an inexact value a condition too.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = 2.000000000000000000000000000000005E+33 / 2
               - 1.0E+33
               ON SIZE ERROR DISPLAY "TIE=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           STOP RUN.

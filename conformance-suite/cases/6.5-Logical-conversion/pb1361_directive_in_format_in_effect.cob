      *>--- conformance-case
      *> id: pb1361_directive_in_format_in_effect
      *> rules: [GR-6.5-1, GR-7.3.24.3-4, 2002-GR-7.2.18.2-4,
      *>    SR-6.2.3.1-p1, GR-6.1-p1, SR-6.3.2-p1, SR-6.4.1-p1]
      *> accept: [2002, 2023]
      *> source-format: fixed
      *> portable: unverified
      *>---
      * ISO/IEC 1989:2023 7.3.3 SR2/SR3, 6.3.2, 7.3.24.3 1) (kb/Work
      * PB1361): a directive line is recognized in the program-text
      * area of the reference format in effect - positions 8-72 in
      * fixed form whatever the sequence area holds, the whole line
      * in free form.
SEQ001 IDENTIFICATION DIVISION.
SEQ002 PROGRAM-ID. PB1361-DIRECTIVE-FORMAT.
SEQ003 PROCEDURE DIVISION.
SEQ004     DISPLAY "FIXED-PART-1".
SEQ005 >>SOURCE FORMAT FREE
DISPLAY "FREE-PART".
                                                                          >>SOURCE FORMAT FIXED
SEQ008     DISPLAY "FIXED-PART-2".
SEQ009     STOP RUN.

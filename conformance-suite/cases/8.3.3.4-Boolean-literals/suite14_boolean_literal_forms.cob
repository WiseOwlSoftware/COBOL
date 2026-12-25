      *>--- conformance-case
      *> id: suite14_boolean_literal_forms
      *> rules: [FMT-8.3.3.4.2, 2014-FMT-8.3.1.2.3.1, SR-8.3.3.1-p2,
      *>    2014-SR-8.3.1.2-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.3.1, the general format: B"..." and B'...',
      *> BX"..." and BX'...', each with no character or more.
      *> A hexadecimal digit stands for four boolean characters
      *> (§2014:8.3.1.2.3.3 GR5): A5 is 10100101. A literal with no
      *> character is a zero-length literal (§2014:8.3.1.2.3.3 GR4,
      *> GR7), whose length is 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BOOLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(8).
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"10100101" TO B1
           IF B1 = B'10100101' DISPLAY "B WITH APOSTROPHES"
           ELSE DISPLAY "B WITH APOSTROPHES DIFFERS" END-IF
           IF B1 = BX"A5" DISPLAY "BX WITH QUOTATION MARKS"
           ELSE DISPLAY "BX WITH QUOTATION MARKS DIFFERS" END-IF
           IF B1 = BX'A5' DISPLAY "BX WITH APOSTROPHES"
           ELSE DISPLAY "BX WITH APOSTROPHES DIFFERS" END-IF
           COMPUTE L = FUNCTION LENGTH (B"") + FUNCTION LENGTH (B'')
               + FUNCTION LENGTH (BX"") + FUNCTION LENGTH (BX'')
           IF L = 0 DISPLAY "NO CHARACTER, LENGTH 0"
           ELSE DISPLAY "NO CHARACTER, LENGTH NOT 0" END-IF
           STOP RUN.

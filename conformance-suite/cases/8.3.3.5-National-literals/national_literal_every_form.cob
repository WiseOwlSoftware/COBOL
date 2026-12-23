      *>--- conformance-case
      *> id: national_literal_every_form
      *> rules: [FMT-8.3.3.5.2, GR-8.3.3.5.4-3, GR-8.3.3.5.4-4,
      *>    2014-FMT-8.3.1.2.4.1, 2014-GR-8.3.1.2.4.3-3,
      *>    2014-GR-8.3.1.2.4.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.2 (§2014:8.3.1.2.4.1): both formats with both
      *> quotation symbols, with characters and without. GR3 and GR4:
      *> without characters the literal is a zero-length literal; a
      *> doubled symbol is one character (SR3); the hexadecimal digits
      *> a to f are equal to A to F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFORMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9.
       01 W PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE L = FUNCTION LENGTH(N"").
           DISPLAY "1=" L.
           COMPUTE L = FUNCTION LENGTH(N'').
           DISPLAY "2=" L.
           COMPUTE L = FUNCTION LENGTH(NX"").
           DISPLAY "3=" L.
           COMPUTE L = FUNCTION LENGTH(NX'').
           DISPLAY "4=" L.
           MOVE N"A""B" TO W.
           DISPLAY "5=" W "]".
           MOVE N'A''B' TO W.
           DISPLAY "6=" W "]".
           MOVE NX"004a004B" TO W.
           DISPLAY "7=" W "]".
           MOVE nx'004A004b' TO W.
           DISPLAY "8=" W "]".
           MOVE N"" TO W.
           DISPLAY "9=" W "]".
           STOP RUN.

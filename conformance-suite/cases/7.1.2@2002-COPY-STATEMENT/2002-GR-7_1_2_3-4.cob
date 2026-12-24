      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-4
      *> rules: [2002-FMT-7.1.2.1, 2014-FMT-7.2.2.1]
      *> accept: [2002, 2014]
      *> files: [CPYSUPA.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.1 and §2014:7.2.2.1: the SUPPRESS phrase after the
      *> text-name, without the optional word PRINTING.
      *> Fails if the phrase is refused, or if the library text is not
      *> copied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYSUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYSUPA SUPPRESS.
       01 WS-C PIC X(3) VALUE "END".
       01 WS-BE PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           MOVE WS-B TO WS-BE
           DISPLAY WS-BE
           DISPLAY WS-C
           STOP RUN.

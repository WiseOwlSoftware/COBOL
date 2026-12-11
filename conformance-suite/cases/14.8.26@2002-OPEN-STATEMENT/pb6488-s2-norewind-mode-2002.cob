      *>--- conformance-case
      *> id: pb6488-s2-norewind-mode-2002
      *> rules: [2002-SR-14.8.26.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2002_open_norewind_io_refused, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.26.2 SR5 - "The NO REWIND phrase may be specified
      *> only when the INPUT or OUTPUT phrase is specified." S is a
      *> sequential file (SR4 holds), opened I-O WITH NO REWIND, so only
      *> SR5 is broken. The refusal sits beside the accepted
      *> g2002_open_norewind_input_output, which writes the granted form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2NOREWINDMODE2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2opn1y.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O S WITH NO REWIND
           STOP RUN.

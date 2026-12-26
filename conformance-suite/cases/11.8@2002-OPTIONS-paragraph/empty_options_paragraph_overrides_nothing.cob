      *>--- conformance-case
      *> id: empty_options_paragraph_overrides_nothing
      *> rules: [2002-GR-11.8.3-1, 2014-GR-11.9.3-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:11.8.3 GR1 (§2014:11.9.3 GR1): the clauses apply to the
      *> source element "and to all source elements contained in that
      *> source element unless overridden by a clause in an OPTIONS
      *> paragraph in a contained source element". The contained
      *> program has an OPTIONS paragraph without any clause, which
      *> §2002:11.8.2 SR1 allows with one period, so nothing overrides
      *> the ARITHMETIC IS STANDARD of the containing program.
      *> §2002:8.8.1.3.1.3 item 3: a standard intermediate data item is
      *> rounded to 31 digits when it is moved to a resultant without
      *> ROUNDED, so 1 / 3 * 3 stores 1.00.
      *> Fails if a contained program with an OPTIONS paragraph starts
      *> from NATIVE: an arithmetic that keeps the quotient as a
      *> truncated decimal stores 0.99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTEMPO.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "OPTEMPI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTEMPI.
       OPTIONS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9V99 VALUE 0.
       01  E PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = 1 / 3 * 3
           MOVE R TO E
           DISPLAY "EMPTY " E
           EXIT PROGRAM.
       END PROGRAM OPTEMPI.
       END PROGRAM OPTEMPO.

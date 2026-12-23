      *>--- conformance-case
      *> id: pb6237-parameter-name-as-index-name
      *> rules: [GR-11.3.4-6, 2014-GR-11.3.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6237 - ISO/IEC 1989:2023 section 11.3.4 GR6:
      *> "Parameter-name-1 may be specified within this class
      *> definition only where an object-class-name or an
      *> interface-name is permitted."
      *>   cite.py: OK  11.3.4 GR6  (General rules)
      *> An index-name (the INDEXED BY phrase of the OCCURS clause) is
      *> declared there, where no object-class-name is permitted.  T is
      *> the parameter-name of P6237 and also the index-name of TBL, so
      *> every expansion would rename the index to its actual.  The
      *> definition is refused at the INDEXED BY word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6237M.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6237M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6237 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC X OCCURS 3 INDEXED BY T.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6237.

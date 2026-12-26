      *>--- conformance-case
      *> id: fixed-size-table-in-an-external-record-85
      *> rules: [1985-SR-VI.5.8.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR8: "If the OCCURS clause is specified in a
      *> data description entry included in a record description
      *> entry containing the EXTERNAL clause, data-name-1, if
      *> specified, must reference a data item possessing the
      *> external attribute". The table has no DEPENDING phrase, so
      *> no data-name-1 is specified and the rule asks for nothing.
      *> The second occurrence is B. Fails if each table of an
      *> external record is asked for an external data-name-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133EXTT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M133-R EXTERNAL.
           05  T PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO M133-R.
           DISPLAY T (2).
           STOP RUN.

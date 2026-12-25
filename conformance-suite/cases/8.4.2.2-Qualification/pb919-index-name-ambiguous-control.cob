      *>--- conformance-case
      *> id: pb919-index-name-ambiguous-control
      *> rules: [SR-8.4.2.2.3-1, 2002-SR-8.4.1.1.2-1,
      *>    2014-SR-8.4.1.1.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb919-index-name-ambiguous: the index-name is
      *> qualified by the name of its table (§2002:8.4.1.1.1 format 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W57PB919C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA VALUE "123".
          05 EA PIC X OCCURS 3 INDEXED BY IX.
       01 TB VALUE "4567".
          05 EB PIC X OCCURS 4 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX OF EB TO 1
           SET IX OF EA TO 2
           DISPLAY EA (IX OF EA) EB (IX OF EB)
           STOP RUN.

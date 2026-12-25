      *>--- conformance-case
      *> id: constant_name_that_is_a_data_name
      *> rules: [2002-SR-8.3.1.1.1-3, 2014-SR-8.3.1.1.1-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 SR3: "the same name may be used as any of the
      *> following types of user-defined words: — constant-name —
      *> data-name — property-name — record-key-name — record-name". K
      *> is a constant-name and a data-name of the group G; K OF G is
      *> the data item.
      *> Fails if the second K is refused, or if K OF G gives the
      *> constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NAMCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS "CONSTANT".
       01 G.
          05 K PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY K OF G
           MOVE "ITEM" TO K OF G
           DISPLAY K OF G
           STOP RUN.

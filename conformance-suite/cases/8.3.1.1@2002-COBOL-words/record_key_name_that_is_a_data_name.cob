      *>--- conformance-case
      *> id: record_key_name_that_is_a_data_name
      *> rules: [2002-SR-8.3.1.1.1-3, 2014-SR-8.3.1.1.1-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 SR3: "the same name may be used as any of the
      *> following types of user-defined words: — constant-name —
      *> data-name — property-name — record-key-name — record-name". K
      *> is the record-key-name of F, made of the parts P1 and P2 of the
      *> record, and a data-name of the group G. READ F KEY IS K OF F
      *> reads by the record key (§2002:8.4.1.1.1, format 6); K OF G is
      *> the data item.
      *> Fails if the second K is refused, or if one is taken for the
      *> other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NAMKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "NAMKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K SOURCE IS P1 P2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 P2 PIC X(2).
          05 T PIC X(5).
          05 P1 PIC X(2).
       WORKING-STORAGE SECTION.
       01 G.
          05 K PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAFIRSTBB" TO R
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
           MOVE "BBOTHERAA" TO R
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
           CLOSE F
           OPEN INPUT F
           MOVE "BB" TO P1
           MOVE "AA" TO P2
           READ F KEY IS K OF F
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY T
           END-READ
           DISPLAY K OF G
           CLOSE F
           STOP RUN.

*>--- conformance-case
*> id: sr-14_9_39_3-33-set-size-not-dynamic-length
*> rules: [SR-14.9.39.3-33]
*> source-format: free
*> portable: unverified
*>---
      *> 14.9.39.3 SR33: "Data-name-3 shall reference a dynamic-length elementary data item." X is a fixed-length item and G is a
      *> group that holds a dynamic-length item: both statements are refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR14939R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       01 G.
          05 D PIC X DYNAMIC LENGTH LIMIT IS 5.
       PROCEDURE DIVISION.
           SET SIZE OF X TO 3
           SET SIZE OF G TO 3
           STOP RUN.

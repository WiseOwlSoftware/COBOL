      *>--- conformance-case
      *> id: sort_table_key_in_an_inner_table
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14,
      *>    2002-SR-14.8.36.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR14 e) (§2014:14.9.36.2 SR14 e),
      *> §2002:14.8.36.2 SR14 e)): a key subordinate to data-name-2
      *> "shall not be subordinate to an entry that is also subordinate
      *> to data-name-2 and contains an OCCURS clause." The OCCURS
      *> clause of ROW-E is above E, the table sorted, not below it, so
      *> the key K is legal.
      *> The rows are 3A 1B 2C and 9D 7E 8F. The statement sorts the
      *> second row, by K: 7E 8F 9D. The first one keeps its order.
      *> Fails if a compiler refuses a key below any OCCURS clause but
      *> that of data-name-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTINTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 ROW-E OCCURS 2 TIMES.
             10 E OCCURS 3 TIMES.
                15 K PIC 9.
                15 V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "3A1B2C" TO ROW-E (1)
           MOVE "9D7E8F" TO ROW-E (2)
           SORT E (2, ALL) ON ASCENDING KEY K
           DISPLAY ROW-E (1)
           DISPLAY ROW-E (2)
           STOP RUN.

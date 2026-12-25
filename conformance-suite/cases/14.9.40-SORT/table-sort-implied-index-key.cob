      *>--- conformance-case
      *> id: table-sort-implied-index-key
      *> rules: [GR-14.9.40.4-21, SR-13.18.60.3-10, SR-13.18.38.3-8, 2002-SR-13.16.58.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The KEY phrase of the OCCURS clause may name an index data item
      *> (§2023:13.18.38.3 SR8 excludes classes boolean, message-tag,
      *> object and pointer), and SORT without a KEY phrase takes its keys
      *> from that clause (§2023:14.9.40.4 GR21). The statement does not
      *> write the name K, so it makes no explicit reference to it
      *> (§2023:8.4.5) and §2023:13.18.60.3 SR10 does not apply. The keys
      *> are 3, 1 and 2, so the ascending order of the tags is 1, 2, 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5SIK1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY J.
             10 K USAGE INDEX.
             10 V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET J TO 3
           SET K (1) TO J
           MOVE "3" TO V (1)
           SET J TO 1
           SET K (2) TO J
           MOVE "1" TO V (2)
           SET J TO 2
           SET K (3) TO J
           MOVE "2" TO V (3)
           SORT E
           DISPLAY V (1) V (2) V (3)
           STOP RUN.

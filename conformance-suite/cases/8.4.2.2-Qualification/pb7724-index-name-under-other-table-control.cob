*>--- conformance-case
*> id: pb7724-index-name-under-other-table-control
*> rules: [SR-8.4.2.2.3-6, 2014-SR-8.4.1.1.2-6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb7724-index-name-under-other-table: IX is qualified by T,
*> "the name of the table with which the index-name is associated"
*> (§2023:8.4.2.2.3 SR6). The second element of ABC is B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC X OCCURS 3 INDEXED BY IX.
       01 U.
          05 V PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC" TO G
           SET IX OF T TO 2
           DISPLAY T (IX)
           STOP RUN.

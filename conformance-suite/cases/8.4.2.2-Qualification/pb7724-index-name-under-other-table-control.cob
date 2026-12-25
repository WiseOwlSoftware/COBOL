*>--- conformance-case
*> id: pb7724-index-name-under-other-table-control
*> rules: [SR-8.4.2.2.3-6, 2014-SR-8.4.1.1.2-6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of
*> pb7724-index-name-under-other-table:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724IXC.
      *> 8.4.2.2.3 SR6 (2014 8.4.1.1.2 SR6): "The qualification of an index-name may include
      *> the name of the table with which the index-name is associated, as well as any name by
      *> which that table may be qualified."  IX is the index of T; V is another
      *> table with an index of its own, and neither T nor a name that qualifies T.  COBOL-2002
      *> gives the qualified index-name its general format alone (8.4.1.1.1 Format 3).
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC X OCCURS 3 INDEXED BY IX.
       01 U.
          05 V PIC X OCCURS 3 INDEXED BY IV.
       PROCEDURE DIVISION.
       MAIN.
           SET IX OF T TO 1.
           DISPLAY "SET".
           STOP RUN.

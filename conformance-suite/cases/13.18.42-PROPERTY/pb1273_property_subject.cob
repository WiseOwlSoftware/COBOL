*>--- conformance-case
*> id: pb1273_property_subject
*> rules: [SR-13.18.42.3-1, SR-13.18.42.3-3, SR-13.18.42.3-5,
*>    2014-SR-13.18.42.2-6, 2014-SR-13.18.42.2-3, 2014-SR-13.18.42.2-5,
*>    2014-SR-13.18.42.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB1273 — the PROPERTY clause's subject is the entry that carries it, and §2023:13.18.42.3's syntax
      *> rules admit exactly these shapes:
      *>   N  — an elementary item SUBORDINATE to a group, uniquely named, not subject to OCCURS: SR2 ("shall not be
      *>        specified for data items subject to an OCCURS clause") and SR3 ("only for an elementary item whose
      *>        name does not require qualification for uniqueness of reference") are both met. GET and SET.
      *>   K  — an item in a CONSTANT RECORD WITH NO SET: SR5 ("If the PROPERTY clause is specified in a data item
      *>        described with the CONSTANT RECORD clause, or in any data item subordinate to a data item described
      *>        with the CONSTANT RECORD clause, the SET phrase shall be specified") — a GET accessor only.
      *>   M  — R1's other member, no clause: no accessor; N2 — a method's LOCAL-STORAGE item, which SR1 ("only in
      *>        the working-storage section of a factory definition or an instance definition") keeps out of the
      *>        object's property name space.
      *> Hand-derived stdout (§2023:13.18.42.4 GR1/GR2 — the implicit GET returns the item, the implicit SET moves to it):
      *>   N=7 K=4
      *>   N=3 K=4
      *>   SHOW N=3 N2=9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1273PM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1273PC
           PROPERTY N
           PROPERTY K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1273PC.
       01  N-E1 PIC X.
       01  K-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1273PC "NEW" RETURNING A.
           MOVE N OF A TO N-E1
           MOVE K OF A TO K-E1
           DISPLAY "N=" N-E1 " K=" K-E1.
           MOVE 3 TO N OF A.
           MOVE N OF A TO N-E1
           MOVE K OF A TO K-E1
           DISPLAY "N=" N-E1 " K=" K-E1.
           INVOKE A "SHOW".
           STOP RUN.
       END PROGRAM PB1273PM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1273PC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 M PIC X VALUE "A".
          05 N PIC 9 VALUE 7 PROPERTY.
       01 CR CONSTANT RECORD.
          05 K PIC 9 VALUE 4 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N2 PIC 9 VALUE 9.
01  N2-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE N2 TO N2-E
           MOVE N TO N-E
           DISPLAY "SHOW N=" N-E " N2=" N2-E.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1273PC.

      *>--- conformance-case
      *> id: initialize_items_in_the_order_of_definition
      *> rules: [GR-14.9.20.4-8, 2014-GR-14.9.19.3-7,
      *>    2002-GR-14.8.19.3-7]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR8: "affected elementary data items are
      *> initialized in the sequence of their definition within the
      *> group data item." By GR4 each is the receiving item of its own
      *> MOVE. X1 receives ZZ. The MOVE to N1 has a sending item that is
      *> not numeric, so EC-DATA-INCOMPATIBLE is set to exist
      *> (§2023:14.6.13.2 rule 2) and the USE procedure is executed. At
      *> that point X1, which is defined before N1, holds ZZ, and X2,
      *> which is defined after it, still holds bb.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INISEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 X1 PIC X(2) VALUE "aa".
           05 N1 PIC 9(2) VALUE 11.
           05 X2 PIC X(2) VALUE "bb".
       01  NG.
           05 NS PIC 9(2) VALUE 22.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D-P.
           DISPLAY X1 " " X2
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "??" TO NG
           INITIALIZE G REPLACING ALPHANUMERIC DATA BY "ZZ"
               NUMERIC DATA BY NS
           DISPLAY "NOT REACHED"
           STOP RUN.

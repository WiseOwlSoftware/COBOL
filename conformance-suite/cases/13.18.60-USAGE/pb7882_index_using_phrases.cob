      *>--- conformance-case
      *> id: pb7882_index_using_phrases
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10,
      *>     2002-SR-13.16.58.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7882 - ISO 2023:13.18.60.3 SR10 (2014:13.18.60.2 SR10,
      *> 2002:13.16.58.2 SR9): "An index data item may be referenced
      *> explicitly only in" a list of places that has the USING phrase of
      *> a procedure division header and of a CALL or INVOKE statement, and
      *> not their RETURNING phrase.
      *> So an index data item goes to a program and comes back through the
      *> USING phrases (occurrence 2 becomes 4: "D"). A group that contains
      *> one is not an explicit reference to it, so the group may be the
      *> RETURNING item of a function ("C", occurrence 3). A method may
      *> return one: the GET method that the PROPERTY clause defines for an
      *> index item has the RETURNING phrase (2002:13.16.40.3 GR1,
      *> 2023:13.18.42.4 GR1), and 2023:9.3.6 rule 6 names a returning item
      *> of usage INDEX ("E", occurrence 5).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7882FG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY I.
       LINKAGE SECTION.
       01  G.
           05  A USAGE INDEX.
       PROCEDURE DIVISION RETURNING G.
       MAIN-PARA.
           SET I TO 3
           SET A TO I
           GOBACK.
       END FUNCTION PB7882FG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7882MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7882CL
           FUNCTION PB7882FG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 TIMES INDEXED BY I.
       01  P USAGE INDEX.
       01  G.
           05  GP USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET I TO 2
           SET P TO I
           CALL "PB7882SB" USING P
           SET I TO P
           DISPLAY E (I)
           MOVE FUNCTION PB7882FG TO G
           SET I TO GP
           DISPLAY E (I)
           INVOKE PB7882CL "PLACE" RETURNING P
           SET I TO P
           DISPLAY E (I)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7882SB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY I.
       LINKAGE SECTION.
       01  A USAGE INDEX.
       PROCEDURE DIVISION USING A.
       MAIN-PARA.
           SET I TO A
           SET I UP BY 2
           SET A TO I
           GOBACK.
       END PROGRAM PB7882SB.
       END PROGRAM PB7882MN.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7882CL.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. PLACE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY I.
       LINKAGE SECTION.
       01  A USAGE INDEX.
       PROCEDURE DIVISION RETURNING A.
       MAIN-PARA.
           SET I TO 5
           SET A TO I.
       END METHOD PLACE.
       END FACTORY.
       END CLASS PB7882CL.

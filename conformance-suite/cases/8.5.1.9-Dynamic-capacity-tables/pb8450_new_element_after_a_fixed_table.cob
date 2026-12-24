      *>--- conformance-case
      *> id: pb8450_new_element_after_a_fixed_table
      *> rules: [GR-8.5.1.9.5-p1, GR-8.5.1.11.3-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8450: a store creates a new element of a table with
      *> the INITIALIZED phrase; the element holds a fixed table of
      *> dynamic-length items, then a table with the INITIALIZED
      *> phrase and another dynamic-length item.
      *>
      *> ISO 8.5.1.9.5: the items the statement does not reference
      *> "are first initialized as though they had been the subject of
      *> a statement of the form INITIALIZE ... WITH FILLER ALL TO
      *> VALUE THEN TO DEFAULT". So D, H and B1 (2 1) hold their VALUE
      *> and B2 (2 1), which has none, is zero; B1 (2 2) holds the
      *> stored "S".
      *>
      *> The second line of each record shows an INITIALIZE statement
      *> of that form over changed items (14.9.20.4 GR5 and GR6). A
      *> compiler that gives an item after the fixed table the storage
      *> of the table's second entry loses a value in one of the two.
      *>
      *> Each record is in turn a plain one, an external one, one
      *> whose address is taken, and an argument passed BY REFERENCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8450I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 TYPEDEF GLOBAL.
          05 A OCCURS DYNAMIC FROM 1 INITIALIZED.
             10 Q OCCURS 2.
                15 D PIC X DYNAMIC LENGTH VALUE "yz".
             10 B OCCURS DYNAMIC FROM 1 INITIALIZED.
                15 B1 PIC X VALUE "b".
                15 B2 PIC 999 COMP.
             10 H PIC X DYNAMIC LENGTH VALUE "q".
       01 G TYPE S1.
       01 X EXTERNAL TYPE S1.
       01 R TYPE S1.
       01 BR TYPE S1.
       01 PT USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PT TO ADDRESS OF R.
           DISPLAY "PLAIN".
           MOVE "S" TO B1 OF G (2 2).
           DISPLAY "[" D OF G (2 1) "][" D OF G (2 2) "]["
               B1 OF G (2 1) "][" B2 OF G (2 1) "]["
               B1 OF G (2 2) "][" H OF G (2) "]".
           MOVE "u" TO D OF G (2 2) H OF G (2).
           MOVE "u" TO B1 OF G (2 1). MOVE 9 TO B2 OF G (2 1).
           INITIALIZE G ALL TO VALUE THEN TO DEFAULT.
           DISPLAY "[" D OF G (2 1) "][" D OF G (2 2) "]["
               B1 OF G (2 1) "][" B2 OF G (2 1) "]["
               B1 OF G (2 2) "][" H OF G (2) "]".
           DISPLAY "EXTERNAL".
           MOVE "S" TO B1 OF X (2 2).
           DISPLAY "[" D OF X (2 1) "][" D OF X (2 2) "]["
               B1 OF X (2 1) "][" B2 OF X (2 1) "]["
               B1 OF X (2 2) "][" H OF X (2) "]".
           MOVE "u" TO D OF X (2 2) H OF X (2).
           MOVE "u" TO B1 OF X (2 1). MOVE 9 TO B2 OF X (2 1).
           INITIALIZE X ALL TO VALUE THEN TO DEFAULT.
           DISPLAY "[" D OF X (2 1) "][" D OF X (2 2) "]["
               B1 OF X (2 1) "][" B2 OF X (2 1) "]["
               B1 OF X (2 2) "][" H OF X (2) "]".
           DISPLAY "ADDRESS OF".
           MOVE "S" TO B1 OF R (2 2).
           DISPLAY "[" D OF R (2 1) "][" D OF R (2 2) "]["
               B1 OF R (2 1) "][" B2 OF R (2 1) "]["
               B1 OF R (2 2) "][" H OF R (2) "]".
           MOVE "u" TO D OF R (2 2) H OF R (2).
           MOVE "u" TO B1 OF R (2 1). MOVE 9 TO B2 OF R (2 1).
           INITIALIZE R ALL TO VALUE THEN TO DEFAULT.
           DISPLAY "[" D OF R (2 1) "][" D OF R (2 2) "]["
               B1 OF R (2 1) "][" B2 OF R (2 1) "]["
               B1 OF R (2 2) "][" H OF R (2) "]".
           DISPLAY "BY REFERENCE".
           CALL "PB8450J" AS NESTED USING BR.
           DISPLAY "[" D OF BR (2 1) "][" D OF BR (2 2) "]["
               B1 OF BR (2 1) "][" B2 OF BR (2 1) "]["
               B1 OF BR (2 2) "][" H OF BR (2) "]".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8450J.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K TYPE S1.
       PROCEDURE DIVISION USING K.
       SUB-P.
           MOVE "S" TO B1 OF K (2 2).
           GOBACK.
       END PROGRAM PB8450J.
       END PROGRAM PB8450I.

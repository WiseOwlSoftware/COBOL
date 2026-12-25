      *>--- conformance-case
      *> id: sort_key_beside_a_variable_table
      *> rules: [2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6,
      *>    SR-14.9.40.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal program of sort-key-of-variable-length: the key C
      *> stands before the group of the table and has a fixed length.
      *> §2002:14.8.36.2 SR6 d). The records come in the order of C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKODO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtkodo.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 C PIC 9.
          05 KG.
             10 T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON C.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY C
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS SHOW
           STOP RUN.
       FEED.
           MOVE 3 TO C
           MOVE "ABC" TO KG
           RELEASE SR
           MOVE 2 TO C
           MOVE "XY" TO KG
           RELEASE SR.
       SHOW.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY C (1:1) KG
               END-RETURN
           END-PERFORM.

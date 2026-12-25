      *>--- conformance-case
      *> id: sort-key-of-variable-length
      *> rules: [2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6,
      *>    SR-14.9.40.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort_key_beside_a_variable_table
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR6 d) (§2014:14.9.36.2 SR6 d)): "A key data
      *> item shall not be a variable-length group, an
      *> occurs-depending-on data item".
      *> §2002:14.8.36.2 SR6 d): "The data items identified by key
      *> data-names shall not be variable-length data items."
      *> §2002:13.16.36.3 GR8: a group with an entry subordinate to it
      *> that specifies the variable-table format of the OCCURS clause,
      *> as KG, is a variable-length data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKODG.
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
<<         SORT SW ON ASCENDING KEY KG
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

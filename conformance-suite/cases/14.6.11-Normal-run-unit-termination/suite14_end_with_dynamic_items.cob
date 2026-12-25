      *>--- conformance-case
      *> id: suite14_end_with_dynamic_items
      *> rules: [GR-14.6.11-6, 2014-GR-14.6.10-5, GR-8.5.1.9.1-2,
      *>    2014-GR-8.5.1.6.3-2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:14.6.10 GR5, of a normal end of the run unit: "Any
      *> resources occupied by dynamic-capacity tables or
      *> dynamic-length elementary items are freed."
      *> The rule acts after the last statement of the run unit, so no
      *> statement can show it, and where the resources were is the
      *> implementor's. What a program can show is the state the rule
      *> is about and the end it belongs to: a table grown to 1000
      *> occurrences and an item of 500 characters, both still occupied
      *> when a called program executes STOP RUN, and a run unit that
      *> ends there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ENDDM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14ENDDS"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM S14ENDDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ENDDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  T OCCURS DYNAMIC CAPACITY IN CAP-T FROM 1
               PIC X(10).
       01  D PIC X DYNAMIC LENGTH LIMIT 1000.
       01  X500 PIC X(500) VALUE ALL "*".
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "LAST" TO T (1000)
           MOVE CAP-T TO E
           DISPLAY "TABLE" E " " T (1000)
           MOVE X500 TO D
           COMPUTE E = FUNCTION LENGTH(D)
           DISPLAY "ITEM " E
           STOP RUN.
       END PROGRAM S14ENDDS.

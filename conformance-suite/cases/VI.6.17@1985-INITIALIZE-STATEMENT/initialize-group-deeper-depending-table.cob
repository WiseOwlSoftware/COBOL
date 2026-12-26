      *>--- conformance-case
      *> id: initialize-group-deeper-depending-table
      *> rules: [1985-SR-VI.6.17.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: initialize-group-deeper-depending-table-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR4: "The description of the data item
      *> referenced by identifier-1 or any items subordinate to
      *> identifier-1 may not contain the DEPENDING phrase of the
      *> OCCURS clause." T, the last item of G, stands in the group H
      *> within G.
      *> Fails if only the first item of G, or only the items directly
      *> below G, are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIODOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  G.
           05  A PIC X.
           05  H.
               10  B PIC X.
               10  T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO G.
<<         INITIALIZE G.
           DISPLAY "(" G ")".
           STOP RUN.

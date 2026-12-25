      *>--- conformance-case
      *> id: g2set05-set-receiver-alphanumeric
      *> rules: [1985-SR-VI.6.23.3-2, SR-14.9.39.3-1, 2014-SR-14.9.35.2-1,
      *>    2002-SR-14.8.35.2-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g2set05-set-receiver-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR1 (§2014:14.9.35.2 SR1, §2002:14.8.35.2
      *> SR1), format 1: "Identifier-1 shall reference a data item of
      *> class index or an integer data item." W-FR of the marked SET
      *> statement is of class alphanumeric. Fails if only the decimal
      *> places of a numeric receiver are examined.
      *> §1985:VI.6.23.3 SR2: "Identifier-1 and identifier-2 must each
      *> reference an index data item or an elementary item described as
      *> an integer."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SET05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC X OCCURS 5 INDEXED BY IX.
       01  W-FR  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3
<<         SET W-FR TO IX
           IF W-FR = "003" DISPLAY "THREE" END-IF
           STOP RUN.

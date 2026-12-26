      *>--- conformance-case
      *> id: corresponding-index-item-in-the-receiver-alone-85
      *> rules: [1985-GR-VI.6.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 GR4: "A data item that is subordinate to D1 or
      *> D2 and contains a REDEFINES, RENAMES, OCCURS, or USAGE IS
      *> INDEX clause is ignored". IXR is an index data item in R1
      *> alone; the IXR of S is alphanumeric. MOVE CORRESPONDING moves
      *> A only. IXR of R1 keeps the occurrence number 3, so the
      *> element shown is C. Fails if the clause is looked for in the
      *> sending item alone: the program is refused, or IXR changes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORIXRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL VALUE "ABCDEF".
           05  E PIC X OCCURS 6 TIMES INDEXED BY IX.
       01  S.
           05  IXR PIC X VALUE "6".
           05  A PIC X VALUE "Z".
       01  R1.
           05  IXR USAGE IS INDEX.
           05  A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3.
           SET IXR OF R1 TO IX.
           SET IX TO 1.
           MOVE "-" TO A OF R1.
           MOVE CORRESPONDING S TO R1.
           SET IX TO IXR OF R1.
           DISPLAY A OF R1 " " E (IX).
           STOP RUN.

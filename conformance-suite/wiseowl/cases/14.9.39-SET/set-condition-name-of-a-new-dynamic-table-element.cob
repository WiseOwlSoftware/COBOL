      *>--- conformance-case
      *> id: set-condition-name-of-a-new-dynamic-table-element
      *> rules: [GR-14.9.39.4-6, GR-14.9.39.4-7, 2014-GR-14.9.35.3-6,
      *>    2014-GR-14.9.35.3-7]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR6 and GR7 (§2014:14.9.35.3 GR6 and GR7): "If
      *> the length of the conditional variable is zero, the SET
      *> statement leaves it unchanged."
      *> The conditional variable is a receiving item, so a subscript
      *> above the capacity of the table creates the element
      *> (§2023:8.5.1.9.3, §2014:8.5.1.6.3.2). No rule gives the length
      *> that the item has there before the SET (§2023:8.5.1.9.5); that
      *> it is zero is the choice of WiseOwl COBOL (D-DL2).
      *> The capacity is 1, then 3 after the SET of the third element,
      *> whose length is zero. After the MOVE it holds a character, and
      *> the SET stores "AB".
      *> Fails if the new element holds the literal, or if the SET does
      *> not create it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KZT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  T OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 5.
               10  E PIC X DYNAMIC LENGTH LIMIT IS 9.
                   88  E-ON VALUE "AB" WHEN SET TO FALSE "CDE".
       01  CE PIC 9.
       01  CX REDEFINES CE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM SHOW.
           SET E-ON (3) TO TRUE.
           PERFORM SHOW.
           DISPLAY "[" E (3) "]".
           SET E-ON (3) TO FALSE.
           DISPLAY "[" E (3) "]".
           MOVE "x" TO E (3).
           SET E-ON (3) TO TRUE.
           DISPLAY "[" E (3) "]".
           STOP RUN.
       SHOW.
           MOVE C TO CE.
           DISPLAY "CAPACITY " CX.

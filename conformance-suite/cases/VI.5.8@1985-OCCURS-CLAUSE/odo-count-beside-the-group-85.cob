      *>--- conformance-case
      *> id: odo-count-beside-the-group-85
      *> rules: [1985-GR-VI.5.8.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.4 GR3a: "If the data item referenced by data-name-1
      *> is outside the group, only that part of the table area that is
      *> specified by the value of the data item referenced by
      *> data-name-1 at the start of the operation will be used."
      *> N is outside the group H, but in the record R that holds H, and
      *> H is a receiving item. With N = 2, H is 2 characters long.
      *> UNSTRING without DELIMITED BY examines as many characters as
      *> the receiving area has (§1985:VI.6.27.4 GR13b): H takes AB, R1
      *> takes CDE, and the pointer ends at 6.
      *> Fails if a counter in the same record gives the receiving group
      *> its maximum length, as GR3b does for one in the group itself:
      *> R1 is FGH then and the pointer 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOBESID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9.
           05  H.
               10  T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01  R1 PIC X(3).
       01  S PIC X(9) VALUE "ABCDEFGHI".
       01  P PIC 99.
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO N.
           MOVE 1 TO P.
           UNSTRING S INTO H R1 WITH POINTER P.
           MOVE P TO P-E.
           DISPLAY "H=[" H "] R1=[" R1 "] P=" P-E.
           STOP RUN.

      *>--- conformance-case
      *> id: SR-13_18_63_3-23
      *> rules: [SR-13.18.63.3-23, 2014-SR-13.18.63.2-20]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR23 (§2014:13.18.63.2 SR20): the subscripts
      *> of the FROM and the TO phrase shall be equal for "all levels
      *> higher than that of the OCCURS clause" with the DYNAMIC phrase.
      *> No level is higher than R or V, so their own subscripts may
      *> differ. In the second record the literals fill the three
      *> elements of V (1) and go on in V (2): line 2 is 1234.
      *> Fails if every subscript but the last must be equal, which
      *> refuses the second record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  R OCCURS DYNAMIC FROM 2.
               10  E PIC X OCCURS 3
                   VALUE "A" "B" "C" FROM (1 1) TO (1 3).
       01  U.
           05  V OCCURS DYNAMIC FROM 2.
               10  W PIC X OCCURS 3
                   VALUES "1" "2" "3" "4" FROM (1 1) TO (2 1).
       PROCEDURE DIVISION.
           DISPLAY E(1 1) E(1 2) E(1 3)
           DISPLAY W(1 1) W(1 2) W(1 3) W(2 1)
           STOP RUN.

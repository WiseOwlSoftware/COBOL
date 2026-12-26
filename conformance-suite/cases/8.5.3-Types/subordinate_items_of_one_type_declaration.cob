      *>--- conformance-case
      *> id: subordinate_items_of_one_type_declaration
      *> rules: [GR-8.5.3.1-p5, 2014-GR-8.5.3-p5, 2002-GR-8.5.3-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of subordinate-items-of-two-type-declarations: B
      *> has the type of A, so the two groups G are of the same type and
      *> the MOVE statement moves the four characters of X.
      *> Fails if a subordinate group is never of the same type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTWOTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05  G.
               10  X PIC X(4).
           05  Z PIC X.
       01  T2 TYPEDEF STRONG.
           05  G.
               10  X PIC X(4).
           05  Z PIC X.
       01  A TYPE T1.
       01  B TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO X OF A
           MOVE "WXYZ" TO X OF B
           MOVE G OF A TO G OF B
           DISPLAY X OF B
           STOP RUN.

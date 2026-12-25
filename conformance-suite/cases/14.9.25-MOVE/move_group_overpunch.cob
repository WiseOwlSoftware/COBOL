*>--- conformance-case
*> id: move_group_overpunch
*> rules: [GR-14.9.25.4-4, 2014-GR-14.9.24.3-4]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> §2023:14.9.25.4 GR4 (§2014:14.9.24.3 GR4): the receiving item is a group, so the move is not an elementary
      *> move and is treated as an alphanumeric to alphanumeric one, "except that there is no conversion of data from
      *> one form of internal representation to another". The three character positions of A, which has no SIGN clause
      *> and so no separate sign, arrive in G as they are, whatever character the implementor writes the sign with. B is
      *> described as A is, so its value is that of A.
      *> Fails if the number is edited to its digits without the sign, as for an elementary alphanumeric receiver:
      *> B is then 123 without a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE -123.
       01 G.
          05 B PIC S9(3) VALUE 0.
       01 E PIC -(3)9.
       PROCEDURE DIVISION.
           MOVE A TO G.
           MOVE B TO E.
           DISPLAY E.
           STOP RUN.

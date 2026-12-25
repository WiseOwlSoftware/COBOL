      *>--- conformance-case
      *> id: move_shorter_group_space_fills_table
      *> rules: [GR-14.9.25.4-9, 2014-GR-14.9.24.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.4 GR9 and §2014:14.9.24.3 GR9: "If the sending
      *> group is shorter than the receiving group, each location
      *> that occupies the excess part is space filled": a
      *> dynamic-length elementary item there gets the length zero,
      *> and a dynamic-capacity table is space filled, which leaves
      *> its capacity and fills each element.
      *> S is as long as the start of R (compatible:
      *> §2023:8.5.1.12.2, a table beyond the shorter group
      *> corresponds to a space-filled one). The two elements of the
      *> table and the last item of R are the excess.
      *> In the last move R is the longer one: "If the sending group
      *> is longer than the receiving group, the character positions
      *> that occupy the excess part are ignored by the operation."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVEXDY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          02 S1 PIC X(3) VALUE "ABC".
       01 R.
          02 R1 PIC X(3).
          02 RT OCCURS DYNAMIC CAPACITY IN RC FROM 1 TO 5.
             03 RE PIC X.
             03 RL PIC X DYNAMIC LENGTH LIMIT 9.
          02 RZ PIC X(2).
       01 C PIC Z9.
       01 E1 PIC Z9.
       01 E2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET RC TO 2
           MOVE "???" TO R1
           MOVE "?" TO RE (1) RE (2)
           MOVE "LEFT" TO RL (1) RL (2)
           MOVE "??" TO RZ
           MOVE S TO R
           MOVE RC TO C
           MOVE FUNCTION LENGTH (RL (1)) TO E1
           MOVE FUNCTION LENGTH (RL (2)) TO E2
           DISPLAY "[" R1 "] CAPACITY" C
           DISPLAY "ELEMENT 1 [" RE (1) "] LENGTH" E1
           DISPLAY "ELEMENT 2 [" RE (2) "] LENGTH" E2
           DISPLAY "LAST ITEM [" RZ "]"
           MOVE "WXY" TO R1
           MOVE "Z" TO RE (1)
           MOVE R TO S
           DISPLAY "LONGER [" S1 "]"
           STOP RUN.

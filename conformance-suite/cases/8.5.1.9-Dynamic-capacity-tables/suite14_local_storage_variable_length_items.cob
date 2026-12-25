      *>--- conformance-case
      *> id: suite14_local_storage_variable_length_items
      *> rules: [2014-SR-8.5.1.6.3-3, SR-8.5.1.9.1-3,
      *>    2014-GR-8.5.1.6.3-p1, GR-8.5.1.9.1-p1, 2014-GR-8.6.3-p12,
      *>    GR-8.6.4-p12, 2014-GR-14.6.2.1.2.1-L2.6,
      *>    GR-14.6.2.3.2-L2.7, 2014-GR-8.5.1.8.2-p2, GR-8.5.1.11.3-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:8.6.3 (§2023:8.6.4): "The persistence of a
      *> variable-length data item is the same as for any other data
      *> item defined in the same data division section." An item of
      *> the local-storage section is in its initial state each time
      *> the element is activated.
      *> The contained program shows the length of LD, which has no
      *> VALUE clause, that of LV, which has one, and the current
      *> capacity of LT, whose OCCURS clause has FROM 2; then it
      *> changes all three. The second activation shows the same
      *> initial values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1571A74.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "IW1571A74"
           CALL "IW1571A74"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IW1571A74.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LD PIC X DYNAMIC LENGTH.
       01  LV PIC X DYNAMIC LENGTH VALUE "abc".
       01  LG.
           02  LT PIC X OCCURS DYNAMIC CAPACITY IN LC FROM 2.
       01  E1 PIC 9.
       01  E2 PIC 9.
       01  E3 PIC 9.
       01  X-E.
           02  E1X PIC X.
           02  E2X PIC X.
           02  E3X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM SHOW-P
           MOVE "xyzzy" TO LD LV
           MOVE "Q" TO LT (7)
           PERFORM SHOW-P
           GOBACK.
       SHOW-P.
           MOVE FUNCTION LENGTH (LD) TO E1
           MOVE FUNCTION LENGTH (LV) TO E2
           MOVE LC TO E3
           MOVE E1 TO E1X
           MOVE E2 TO E2X
           MOVE E3 TO E3X
           DISPLAY X-E.
       END PROGRAM IW1571A74.
       END PROGRAM W1571A74.

      *>--- conformance-case
      *> id: GR-8_6_4-p12
      *> rules: [GR-8.6.4-p12, GR-8.6.4-p2, 2014-GR-8.6.3-p12,
      *>    2014-GR-8.6.3-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.6.4: an item has an initial and a last-used state. "A
      *> variable-length data item is in its initial state at the start
      *> of processing and reverts to its initial state under the same
      *> circumstances as defined for other data items." D864W finds
      *> its working-storage items in the initial state in the first
      *> activation and after CANCEL: capacity 2 from FROM 2, "AB" from
      *> VALUE. In the second activation they are in the last-used
      *> state: capacity 4, length 5. The local-storage item is in the
      *> initial state in each activation.
      *> Fails if a state is not kept between two activations, is kept
      *> after CANCEL, or if the local-storage item is kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D864V.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "D864W"
           CALL "D864W"
           CANCEL "D864W"
           CALL "D864W"
           STOP RUN.
       END PROGRAM D864V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D864W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2.
       01 D PIC X DYNAMIC LENGTH VALUE "AB".
       01 CE PIC X.
       01 LE PIC X.
       01 LN PIC 9.
       LOCAL-STORAGE SECTION.
       01 LD PIC X DYNAMIC LENGTH VALUE "Q".
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE CAP TO LN
           MOVE LN TO CE
           MOVE FUNCTION LENGTH (D) TO LN
           MOVE LN TO LE
           DISPLAY "CAP=" CE " LEN=" LE " LD=" LD
           MOVE "Z" TO E (4)
           MOVE "ABCDE" TO D
           MOVE "LONG" TO LD
           GOBACK.
       END PROGRAM D864W.

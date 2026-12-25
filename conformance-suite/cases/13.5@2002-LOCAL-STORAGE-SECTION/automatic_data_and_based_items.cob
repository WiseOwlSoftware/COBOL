      *>--- conformance-case
      *> id: automatic_data_and_based_items
      *> rules: [2002-GR-13.5.3-1, 2002-GR-13.16.5.3-2,
      *>    2002-GR-14.5.2.1.2.1-L2.4, 2014-GR-14.6.2.1.2.1-L2.4,
      *>    GR-14.6.2.3.2-L2.5, 2014-GR-13.6.3-2, 2002-GR-13.5.3-2,
      *>    GR-13.6.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.5.3 GR1: the items of the section are automatic
      *> data: each activation has its own, and a recursive one
      *> does not reach those of its caller. LCLREC calls itself
      *> with 3, 2 and 1; each activation puts its argument in LV,
      *> calls, and shows LV after the return: 1, 2, 3. An item
      *> common to all would show 1 three times. LI has its initial
      *> value again in each (GR2): NEW.
      *> §2002:13.16.5.3 GR2: the pointer of a based item "has an
      *> initial value of NULL". The based item of the local-
      *> storage section has it in each activation, though the one
      *> before has set its own; that of the working-storage
      *> section has it in the first and is set after that
      *> (§2002:8.6.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCLMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "LCLREC" USING BY CONTENT N
           STOP RUN.
       END PROGRAM LCLMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCLREC IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT PIC X(3) VALUE "WST".
       01  WB PIC X(3) BASED.
       LOCAL-STORAGE SECTION.
       01  LV PIC 9.
       01  LV-X PIC X.
       01  LI PIC X(3) VALUE "NEW".
       01  LB PIC X(3) BASED.
       01  NEXT-N PIC 9.
       LINKAGE SECTION.
       01  K PIC 9.
       PROCEDURE DIVISION USING K.
       REC-PARA.
           MOVE K TO LV
           MOVE LV TO LV-X
           DISPLAY "IN " LV-X " " LI
           IF ADDRESS OF LB = NULL
               DISPLAY "LOCAL BASED NULL"
           ELSE
               DISPLAY "LOCAL BASED SET"
           END-IF
           IF ADDRESS OF WB = NULL
               DISPLAY "WORKING BASED NULL"
           ELSE
               DISPLAY "WORKING BASED SET"
           END-IF
           MOVE "OLD" TO LI
           SET ADDRESS OF LB TO ADDRESS OF WT
           SET ADDRESS OF WB TO ADDRESS OF WT
           IF K > 1
               COMPUTE NEXT-N = K - 1
               CALL "LCLREC" USING BY CONTENT NEXT-N
           END-IF
           MOVE LV TO LV-X
           DISPLAY "OUT " LV-X " " LI " " LB
           EXIT PROGRAM.
       END PROGRAM LCLREC.

      *>--- conformance-case
      *> id: global_depending_table_read_in_a_contained_program
      *> rules: [GR-13.18.27.4-1, GR-13.18.27.4-2, 2014-GR-13.18.27.3-2,
      *>    2002-GR-13.16.25.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.4 GR2 (§2014:13.18.27.3 GR2, §2002:13.16.25.3
      *> GR2): "A statement in a program contained directly or
      *> indirectly within a program that describes a global name may
      *> reference that name without describing it again."
      *> The global table TBL occurs CNT times, and CNT is global too.
      *> The contained program describes neither. CNT is 3: it sees the
      *> table with three elements, ABC, whose length is 3, and the
      *> second element.
      *> Fails if the name of the table or of its element is unknown
      *> there, or if the number of occurrences is not taken from CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLBODOO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 GLOBAL VALUE 3.
       01 TBL GLOBAL.
          05 ELT PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       PROCEDURE DIVISION.
           MOVE "ABC" TO TBL
           CALL "GLBODOI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLBODOI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LEN PIC 9.
       01  LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(TBL) TO LEN
           DISPLAY TBL
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           DISPLAY ELT(2)
           GOBACK.
       END PROGRAM GLBODOI.
       END PROGRAM GLBODOO.

      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p7
      *> rules: [2002-GR-8.3.1.1.1-p10]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 p10: "Except for method-names and
      *> property-names, when two or more source elements identify
      *> something with the same externalized name, they refer to the
      *> same instance."
      *> Two programs describe SHARED-ITEM as EXTERNAL. What the called
      *> one moves to it is there after the return.
      *> Fails if each program has an item of its own: the second line
      *> is then HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO SHARED-ITEM
           DISPLAY SHARED-ITEM
           CALL "EXTSUB"
           DISPLAY SHARED-ITEM
           STOP RUN.
       END PROGRAM EXTMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "WORLD" TO SHARED-ITEM
           GOBACK.
       END PROGRAM EXTSUB.

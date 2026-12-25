      *>--- conformance-case
      *> id: call_dynamic_length_item_by_format_1
      *> rules: [SR-14.9.4.3-12, 2014-SR-14.9.4.2-12]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR12: "Identifier-2 shall not reference a
      *> variable-length group." D is no group: it is a dynamic-length
      *> elementary item, and no rule of format 1 keeps it out. By
      *> reference, the called program shares the storage of D
      *> (§2023:14.2.3 GR8): it displays abc, and the four characters
      *> it stores are in D after the CALL statement.
      *> Fails if every operand whose length varies is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLDYNF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abc" TO D
           CALL "CALLDYNF1S" USING D
           DISPLAY "AFTER [" D "]"
           STOP RUN.
       END PROGRAM CALLDYNF1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLDYNF1S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING L.
       SUB-P.
           DISPLAY "IN [" L "]"
           MOVE "wxyz" TO L
           GOBACK.
       END PROGRAM CALLDYNF1S.

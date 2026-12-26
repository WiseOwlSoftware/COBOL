      *>--- conformance-case
      *> id: group_table_opens_at_its_minimum
      *> rules: [GR-14.6.2.3.2-L2.6, 2014-GR-14.6.2.1.2.1-L2.5]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2 GRL2.6 (§2014:14.6.2.1.2.1 GRL2.5): "For each
      *> dynamic-capacity table, except where the table is defined by an
      *> elementary entry with a VALUE clause, the capacity of the table
      *> is set to the minimum capacity specified in the corresponding
      *> OCCURS clause. If the INITIALIZED keyword is present in the
      *> OCCURS clause, all the occurrences, if any, of the table are
      *> then initialized."
      *> G is a group entry. The VALUE clauses stand below it, so the
      *> exception does not hold and its capacity is the minimum, 2.
      *> The VALUE clauses give both occurrences AB and 4. Fails if a
      *> VALUE clause below the table gives it the expected capacity:
      *> 10.
      *> H has the INITIALIZED phrase and no FROM phrase, so its minimum
      *> capacity is zero and there is no occurrence to initialize: its
      *> capacity stays 0. Fails if the initialization stores into a
      *> first occurrence and so creates it: 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GTOPMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
          05 G OCCURS DYNAMIC CAPACITY IN CGV FROM 2 TO 10.
             10 GA PIC X(2) VALUE "AB".
             10 GB PIC 9 VALUE 4.
       01 GH.
          05 H OCCURS DYNAMIC CAPACITY IN CZ TO 9 INITIALIZED.
             10 HA PIC X(2).
             10 HB PIC 9.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CGV TO E
           DISPLAY "GROUP WITH VALUES " E
           MOVE GB (1) TO E
           DISPLAY GA (1) E
           MOVE GB (2) TO E
           DISPLAY GA (2) E
           MOVE CZ TO E
           DISPLAY "INITIALIZED, NO MINIMUM " E
           STOP RUN.

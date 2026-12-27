- **D-85-GROUP-CATEGORY — a group item is of the category alphanumeric: the FILE STATUS item at COBOL-85.**
  This entry speaks for COBOL-85. A group item is of the category alphanumeric. <!-- maintainers: Row `1985-SR-VII.2.5.3-2`. --> The FILE STATUS
  item "must be defined in the Data Division as a two-character data item of the category alphanumeric" (`§1985:VII.2.5.3
  SR2`). The 1985 text gives a group item the class alphanumeric and names no category for it. This compiler accepts a FILE
  STATUS item that is a group, a group of two numeric items included, as GnuCOBOL does (`cobc/tree.c#cb_tree_category` gives
  every field that has subordinate items the category alphanumeric; `cobc/typeck.c#validate_file_status` accepts a
  two-character item of that category; read in the source of GnuCOBOL 3.3-dev, not run). Decided by the order of precedence (the
  text leaves the choice, GnuCOBOL decides). <!-- maintainers: Witnesses:
  `conformance:cases/VII.2.5@1985-FILE-STATUS-CLAUSE/pb5870_file_status_group_item_85` (made a case) pins the group item; `conformance:cases/VII.2.5@1985-FILE-STATUS-CLAUSE/g85_y94` is the row's own case. -->

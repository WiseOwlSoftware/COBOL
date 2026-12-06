- **D-85-FILE-STATUS-SIZE — "two-character" for the FILE STATUS item is measured in character positions of its storage at COBOL-85 (kb/Work PB6745).**
  This entry speaks for COBOL-85, row `1985-SR-VII.2.5.3-2`. The FILE STATUS item "must be defined in the Data Division as a
  two-character data item of the category alphanumeric" (`§1985:VII.2.5.3 SR2`). The 1985 text measures an item's size two
  ways:
  - `§1985:IV.4.3.4`: "the number of characters in standard data format of the item. Synchronization and usage may cause a
    difference between this size and that required for internal representation";
  - `§1985:III.2` defines a character position as "the amount of physical storage required to store a single standard data
    format character whose usage is DISPLAY".

  The two measures differ only for a group that holds a COMPUTATIONAL item. A group of one `PIC 99 COMP` is two characters
  by the first measure and one character position by the second. The text does not say which measure SR2 uses, so this
  compiler takes the second: the item's storage. A two-character status value has to be stored in that storage.

  GnuCOBOL decides the same way (CLAUDE.md rule 1: the text leaves the choice, and GnuCOBOL decides). `cobc -std=cobol85`
  refuses a group of one `PIC 99 COMP` ("FILE STATUS 'FSC' must be 2 characters long") and accepts a group of one
  `PIC 9(4) COMP`, as this compiler does with COBOL2455. Run 2026-12-03, probes `fs2.cob` and `fs4.cob` in
  `E:/COBOL-coord/scratch/reread-1985-pb6745/gc/`. That a group is admitted at all is D-85-GROUP-CATEGORY. The refuter's probes
  are `f8_grp_comp.cob`, `f8b`, `f8c_grp_comp.cob`, `f8d` and `f8e` under
  `E:/COBOL-coord/scratch/reread-1985-pb6745/out/refute-1985-p6745-a/src/`.

- **D-SMF — the short-record fill of a SORT/MERGE transfer (§2023:14.9.40.4 GR7, GR16; §2023:14.9.24.4 GR2, GR13)**: three
  readings. **(a) Arm b) is the run-time selection.** "multiple record description entries … and the descriptions include a
  SELECT WHEN clause" (a file with a CODE-SET or FORMAT clause, whose SELECT WHEN clauses are evaluated, §2023:13.18.51.4 GR1) takes the space its
  SELECTED description names: the national space when that entry is described as national, the alphanumeric one otherwise;
  a file with several record descriptions and no
  SELECT WHEN clause takes c), the alphanumeric space. **(b) SORT GR16 a) / b) print "file-name-2"** where the rule's
  own lead-in (GR16: "If the file referenced by file-name-3 contains only fixed-length records") and its MERGE twin
  (GR13 a), file-name-4) name the GIVING file: a slip of the standard, read against the GIVING file.
  File-name-2 is the USING file, which a SORT with an input procedure does not have. The program that reads the output thus
  finds spaces of the class its record describes, and SORT and MERGE write the same file; COBOL-2002 and COBOL-2014 have the
  same words and the same reading (§2002:14.8.36.3 GR15, §2014:14.9.36.3 GR16). **(c) A LINE
  SEQUENTIAL or variable-length GIVING file has no fixed record length to fill to**: §2023:14.9.51.4 GR21 strips the
  trailing spaces of a line sequential record on write, and a variable-length file keeps each record at its own size,
  so the rule's fill is applied to fixed-length files only. Arm a) is tested on
  the file's own record descriptions alone; the fill a READ gives a short record (§2023:14.9.30.4 GR15) is a separate rule.
  <!-- maintainers: `CobolFile.SelectedRecordIsNational`, from `RecordFormat.SelectedIsNational`; `FileModel.ShortRecordFillNational`, emitted by
  `SortTransferEmitter.ShortRecordFillNational`, never the connector's per-record-area national flag. Golden
  `conformance:cases/14.9.24-MERGE/pb1140_sort_merge_short_record_fill`; the GIVING file against the USING file and an input
  procedure: `conformance:wiseowl/cases/14.9.40-SORT/sort_giving_fill_follows_the_output_record`. -->

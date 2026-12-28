- **D-INITIALIZE-VALUE-OCCURRENCE — INITIALIZE with the VALUE phrase and an occurrence that the VALUE clause gives no value.** The table format of the VALUE clause can
  give values to some occurrences of a table element and none to others: `05 T PIC X OCCURS 3 TIMES VALUES ARE "A" "B" FROM (1) TO (2)`. From COBOL 2014 on,
  an occurrence qualifies by the VALUE phrase only where the clause "specifies a value for the particular occurrence of the elementary data item"
  (§2014:14.9.19.3 GR5 c, §2023:14.9.20.4 GR5 c). COBOL 2002 asks only that such a clause "is specified in the data description entry of the elementary data item"
  (§2002:14.8.19.3 GR5 c), and then takes as the sending operand the literal "that corresponds to the occurrence being initialized" (GR6 a),
  which does not exist for the third occurrence of `T`. Wise Owl COBOL gives COBOL 2002 the result of the later editions: the VALUE phrase does not
  select such an occurrence. It takes the value of the REPLACING phrase of its category; without one, the figurative constant of the
  DEFAULT phrase; and with neither phrase it keeps its value. On a group of `T` that holds `XYZ`, `ALL TO VALUE` gives `ABZ`, with `REPLACING ALPHANUMERIC
  DATA BY "?"` the result is `AB?`, and with `TO DEFAULT` the third occurrence is a space.
  <!-- maintainers: Witness: `conformance:wiseowl/cases/14.9.20-INITIALIZE/initialize_occurrence_a_table_value_leaves_out`. -->

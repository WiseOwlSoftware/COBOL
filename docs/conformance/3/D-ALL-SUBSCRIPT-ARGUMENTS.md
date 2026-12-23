- **D-ALL-SUBSCRIPT-ARGUMENTS — where a table (ALL) may stand in a function's argument list, and a range that gives too few
  arguments.** This entry speaks for every edition (`§1989:A.2.2`, `§2002:15.2`, `§2014:15.3`, `§2023:15.3`; the words are the
  same but for the dynamic-capacity table of 2014 and 2023).
  **(1) The position.** "When the definition of a function permits an argument to be repeated a variable number of times, a table
  may be referenced by specifying the data-name and any qualifiers that identify the table, followed immediately by subscripting
  where one or more of the subscripts is the word ALL." Reading P: the table stands only for the repeated argument, so
  `SUBSTITUTE (T (ALL))` and `TRIM (T (ALL) LEADING)`, whose table is at argument-1, are not permitted. Reading Q: the condition
  is on the definition of the function, and the table may be any argument, or all of them. The sentence names the function's
  definition and puts no condition on the argument the table stands for, and the effect, "as if each table element associated
  with that subscript position were specified", needs none: the elements take the places of the format in order. Decided:
  reading Q, for each function whose general format repeats an argument (MAX, SUM, CONCAT, PRESENT-VALUE, SUBSTITUTE, TRIM
  and the others); on any other function the ALL is refused (COBOL1645). GnuCOBOL 3.2.0 gives no
  guidance: it takes no ALL subscript in a function reference (a syntax error for CONCATENATE and PRESENT-VALUE alike).
  **(2) Too few arguments.** The number of elements in a range that depends on an OCCURS DEPENDING ON object or on a table's
  capacity is a run-time value, so the program is accepted whatever the number may be. `§2023:15.3` calls the result undefined
  when the range gives no argument at all (determination ALL-SUBSCRIPT-NO-OCCURRENCE); it does not say what happens when the
  range gives one element and the format requires an argument after argument-1: `CONCAT (T (ALL))`, `PRESENT-VALUE (T (ALL))`
  and `SUBSTITUTE (T (ALL))` with one element current. The reference then stands for one the general format does not have, and
  no returned value rule gives it a value. Decided: the same answer as no argument at all, since the repeated argument, which
  the format requires, has none. EC-ARGUMENT-FUNCTION is raised when checking for it is enabled, and the reference ends the run
  unit by that name when it is not (COBOL-85 has no exception condition: the run unit ends, D-85-ARGUMENT-BREACH). A table with
  a fixed OCCURS count has its number at compile time and is refused there (COBOL1504).
  A list that is long enough but has the wrong shape is a different case, with the result of row DOC-A.1-90 when checking is not
  enabled, a zero-length value: an argument-2 of SUBSTITUTE without its argument-3, a keyword that an enumerated element
  puts before an argument-3, and TRIM's LEADING or TRAILING after a table with more than one element in its range.
  Code: `IntrinsicBinder.TryBindAllArgument`, `BindSubstitute` and `BindTrim`; `IntrinsicArguments.RequireArguments`;
  `CobolIntrinsics.SubstituteFlat` and `TrimEnumerated`. Witnesses: `conformance:cases/15.3-Arguments/pb7935_all_subscript_argument_1`,
  `conformance:cases/15.3-Arguments/pb7934_all_subscript_run_time_count`,
  `conformance:cases/15.3-Arguments/pb7934_present_value_run_time_count`,
  `conformance:cases/15.3-Arguments/pb7934_present_value_dynamic_table`,
  `conformance:wiseowl/cases/15.3-Arguments/pb7934_all_subscript_too_few_arguments` and
  `conformance:wiseowl/cases/15.3-Arguments/pb7934_present_value_too_few_arguments`.

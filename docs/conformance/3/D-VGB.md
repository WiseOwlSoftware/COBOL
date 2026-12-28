- **D-VGB — a BY REFERENCE formal's FIXED table stored past the capacity of the argument's dynamic-capacity table
  creates the occurrences the callee stored into.** §2023:14.2.3 GR8: "the activated runtime element operates
  as if the formal parameter occupies the same storage area as the argument". A formal table of a fixed (or DEPENDING)
  occurrence count opposite the argument's dynamic-capacity table is legal when the two correspond and match (§2023:8.5.1.12.1,
  §2023:8.5.1.12.2; §2023:8.5.1.12.3 sentence 3: the dynamic-capacity table "is considered to be the same length as the
  corresponding table"), and the callee may subscript it up to its own count. A store to an occurrence past the
  argument's current capacity is therefore a receiving reference to the dynamic-capacity table whose subscript "exceeds
  the current capacity of the table", and §2023:8.5.1.9.3 says what that does: "a new element is automatically created and the
  capacity of the table is increased to the value given by the subscript" (intermediate occurrences too). The occurrences it creates are
  initialized: §2023:8.5.1.9.5, with INITIALIZED, "any elementary items not referenced as receiving operands in a statement
  that creates new elements in that table are first initialized as though they had been the subject of a statement of the
  form INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO DEFAULT", so the intermediate occurrences and every item of a
  created one the callee did not store hold the element's VALUE, exactly as the same store made in the caller leaves them.
  The formal is a view of the argument's storage, never a copy of it: every store is at once visible under the argument's own name, under a
  second formal passed the same argument, in a GLOBAL or EXTERNAL item that is that storage, and in an element the formal is
  passed on to.
  **Determination (the latitude the standard leaves):** (i) read through the formal, an occurrence
  the argument lacks shows, when the table writes INITIALIZED, what the occurrence the table creates holds, the §2023:8.5.1.9.5 NOTE's
  "functionally identical to one where the intermediate occurrences are physically allocated and, if specified,
  initialized"; without the phrase, whose created contents §2023:8.5.1.9.5 leaves "undefined", it shows
  spaces. Reading creates nothing (§2023:8.5.1.9.3 acts on a receiving reference only). (ii) A store past the capacity creates the
  occurrence whatever it stores: the INITIALIZED default, SPACES, the element's VALUE. A store of the whole group, or of the
  whole table, refers to every occurrence the formal's table has. (iii) An argument's FIXED table opposite a formal's
  dynamic-capacity table is "treated as though it were a dynamic-capacity table whose capacity is either its fixed number of
  occurrences or the value of the DEPENDING operand, as applicable" (§2023:8.5.1.12.3), so the formal's capacity starts there in each activation. A fixed table has no more
  occurrences: one the formal creates past the last one belongs to the formal alone and ends with the activation. One the formal
  deletes, by a lower capacity, stays in the argument, space filled as §2023:14.6.9.2 fills the occurrences a sending table lacks; one
  created there again starts with the initial values of the formal's description. The same law holds one level
  down for a table nested in an element, whichever of the pair's tables is the dynamic-capacity one, and for a CALL, an INVOKE of
  a typed or a universal object reference and a user-defined function alike. A BY CONTENT formal is a record "allocated by the activating runtime element"
  that does "not occupy the same storage area as the argument" (§2023:14.2.3 GR9), filled as by a MOVE, so past the sending
  capacity its fixed table holds the MOVE's space fill (§2023:14.6.9.2 GR2) and nothing returns. <!-- maintainers: `StorageView` over `StorageViewPlan`, chosen by
  `AreaArgumentAdapter.Area`; docs/INTERPROGRAM_DESIGN.md "Which pairs share" has the table of pairs. An activator that states no storage area (a .NET
  host) crosses by the carriers of `VarGroupConversion`, whose `Overlay` applies the same rule at the return. Witnesses:
  `conformance:cases/14.2-Procedure-division-structure/rearranged_formals_share_the_argument_call` (and `_invoke`, `_function`),
  `conformance:cases/14.2-Procedure-division-structure/rearranged_formals_share_nested_tables_call`,
  `conformance:cases/14.2-Procedure-division-structure/statements_through_rearranged_formals`,
  `conformance:cases/_unassigned/pb2690_fixed_table_formal_grows_dynamic_argument_call`,
  `conformance:cases/_unassigned/pb2690_fixed_table_formal_grows_vlg_element_table_call`,
  `conformance:cases/_unassigned/pb2690_fixed_table_formal_grows_dynamic_argument_invoke`, `conformance:cases/14.2-Procedure-division-structure/pb965_vlg_into_fixed_invoke`,
  `conformance:cases/_unassigned/pb2690_initialized_created_occurrences_call`, `conformance:cases/_unassigned/pb2690_initialized_created_occurrences_invoke`,
  `conformance:cases/_unassigned/pb2690_store_of_shown_image_grows_capacity_call`,
  `conformance:cases/_unassigned/pb2690_store_of_shown_image_grows_capacity_invoke`,
  `conformance:cases/_unassigned/pb2690-fixed-table-formal-grows-dynamic-argument-below-2014`,
  `conformance:cases/_unassigned/pb2690-initialized-created-occurrences-below-2014`,
  `conformance:cases/_unassigned/pb2690-store-of-shown-image-grows-capacity-below-2014`. -->

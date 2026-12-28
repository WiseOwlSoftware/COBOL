- **D-CORRFILLER — an item under a FILLER group corresponds (§2023:14.7.6 rules 1 and 5).** Rule 1
  excludes the data item that is itself "implicitly or explicitly described with the keyword FILLER" and pairs items
  with "the same data-name and the same qualifiers, if any, up to, but not including, D1 and D2". The qualifiers are names: "Qualification is the specification of superordinate names from
  the hierarchy to which a user-defined name belongs. The superordinate names are called qualifiers"
  (§2023:8.4.2.2.1), and a FILLER group has none to give ("Under no circumstances shall a FILLER
  item be referred to explicitly.", §2023:13.18.20.4 GR1). So an item subordinate to a FILLER group has the qualifiers it
  would have beside that group, and **Wise Owl COBOL pairs it with a namesake standing there on the other side**, for
  MOVE, ADD and SUBTRACT CORRESPONDING alike. Rule 5 is where the standard names the intermediate groups that cut
  their subordinates off, "when the group item contains an OCCURS or REDEFINES clause", so a FILLER group carrying either clause still excludes its whole subtree. The standard controls here,
  so the order of precedence (ISO, then GnuCOBOL, then IBM or Micro Focus) never reaches the model implementations;
  GnuCOBOL, which matches CORRESPONDING members by name one level at a time, is understood to skip a FILLER group's
  subtree, which this reading departs from (not measured). The rejected
  reading, which no clause supports, cuts off every
  FILLER group's subtree and silently skips the pair. The same reading governs rule 6's uniqueness count,
  which stands a FILLER group's subordinates at the group's level. <!-- maintainers: Implemented at
  `CorrespondingBinder.cs#CorrMembers`, pinned by `conformance:cases/14.7.6-CORRESPONDING/pb229_corresponding_filler_group_rule4`. -->

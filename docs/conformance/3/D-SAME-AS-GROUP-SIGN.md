- **D-SAME-AS-GROUP-SIGN — the SIGN clause of a group above data-name-1 breaks no rule of the subject of a SAME AS clause** (rows `GR-13.18.49.4-5`,
  `2014-GR-13.18.49.3-5`, `2002-GR-13.16.47.3-5`). When a group above data-name-1 "contains a SIGN clause, the effect is as though that SIGN clause had been
  specified for the subject of the entry" (§2023:13.18.49.4 GR5, §2014:13.18.49.3 GR5, §2002:13.16.47.3 GR5). In
  `01 G SIGN LEADING SEPARATE. 05 A PIC X(3). 05 E PIC S9(3) USAGE COMP. 01 Z SAME AS A. 01 S SAME AS E.` A and E conform, because the
  clause is their group's. **WiseOwl COBOL's reading:** Z and S conform too, and the clause has no effect on them. GR5 is a general rule
  and gives the effect of the clause, and "The SIGN clause applies only to numeric items whose picture character-string contains the symbol 'S'"
  (§2023:13.18.52.4 GR1, §2014:13.18.52.3 GR1, §2002:13.16.50.3 GR1). The purpose of SAME AS is that a data-name "has the same description as that specified by
  another data description entry" (§2023:13.18.49.1, §2014:13.18.49, §2002:13.16.47), so the copy of an item that conforms conforms. **Rejected reading:** "specified for the subject"
  makes the clause one the subject specifies, and the syntax rules then refuse Z, which is not numeric, and S, whose usage is neither display nor national (§2023:13.18.52.3 SR1
  and SR2, §2014:13.18.52.2, §2002:13.16.50.2). The words of GR5 leave it open, so the test of the point is WiseOwl COBOL's own. A SIGN clause that
  data-name-1 itself writes is refused at data-name-1 where it breaks a rule (**COBOL2422**), and the copy does not repeat the report.
  Pinned by `conformance:wiseowl/cases/13.18.49-SAME-AS/pb9142_same_as_sign_of_group`.

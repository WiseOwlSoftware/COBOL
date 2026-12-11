# PB5577 stage S3: the CLASS clause and the content-validation entries (2026-12-11, account 1, w20262462a)

Built: VALIDATE stage three, content validation (§2002:14.8.46.3 GR6c; §2023:14.9.50.4 GR6), and stage five's EC-VALIDATE-CONTENT.

- The CLASS clause (§2002:13.16.11) binds from COBOL-2002. SR1 (a subject not of class alphabetic, alphanumeric or national) is
  COBOL9446. Its operand is a class condition bound once per entry by the class condition's own rules (`ValidateBinder.ClassTest`),
  and is retargeted to each element it checks. A group's CLASS clause applies to each subordinate elementary item (GR4).
- The level-88 content-validation entries (VALUE format 5, §2002:13.16.61), named or nameless, bind their value sets as a format-3
  entry does and are recorded with their conditional variable. A named entry is also an ordinary condition-name (§2023:13.16.4 GR4).
- Refused with COBOL9446: VALID and INVALID for one conditional variable (SR27), and a WHEN SET TO FALSE phrase on a format-5 entry,
  which the format does not print.
- The connective pairing (§2002:13.16.61.2 SR29) is COBOL2177. A descending THRU range cites the format-5 rule (SR28) and stays
  COBOL2961.
- Stage three's test per element is the AND of its CLASS tests and its entries. A false WHEN omits its entry (GR22). VALID sets are
  united, and the test is also true when no VALID entry applies (GR23). INVALID sets are united and negated (GR24).
- Where §2002:13.16.16.3 GR1 makes the check read the default value, stage three reads the default temporary under the GR1 condition.
  This happens for a DEFAULT clause's value or a national group's default.
- The indicator is one bit per kind. A content check runs only when the element's format test holds (GR5), and asks that test again
  of the unchanged content. VARYING moves to S4, because only the WHEN and INVALID WHEN conditions read its counters.

Staged refusals (COBOL7363, S4):
- A WHEN condition that reads storage of the operand. GR1 makes such a read take the default.
- A container's entry with a WHEN phrase, validated in a contained program.
- A group CLASS clause over a subordinate of another class.

Rows: 29 rows re-witnessed by the record_verdicts batch `w20262462a-pb5577-s3`. The CLASS rows (13.18.11) and the VALUE format-5
rows (13.18.63 GR24-29, SR36-39; GR-13.16.4-4) now name the built code and the new goldens. The declined goldens are retired from 12
VALIDATE rows. The verdicts stay DOCUMENTED-NON-SUPPORT while A.4.14 is Not claimed (S5 flips them).

Goldens:
- `cases/14.9.50-VALIDATE/pb5577-validate-content-stage` (2002, 2014, 2023);
- the refusals `pb5577-class-numeric-subject`, `pb5577-valid-and-invalid`, `pb5577-content-entry-false`,
  `pb5577-content-entry-connective` and `pb5577-content-entry-descending`;
- `pb3831-validate-class-boolean` and `pb563-validate-value-format5-no-connective`, now accepted programs.

`declined-validate-class`, `declined-validate-value-format5` and `-anon` are deleted.

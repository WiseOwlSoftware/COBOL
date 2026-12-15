## Entry 4767 — 2026-12-14 12:33 PST — The portability lint reads the orders a literal alphabet fixes

The conformance suite's portability lint refused every ordering read under an ALPHABET of literals unless both operands
were listed literals, a pair that legal 1985 source never writes (§1985:VI.6.3.1.1 requires a variable in a relation). It
also refused every THRU range between two literals and every SORT key unless the sequence was STANDARD-1 or STANDARD-2.
§1985:VI.4.5.4 GR4d fixes much more of a literal alphabet than that, so two PB7024 tests of the program collating
sequence sat as `portable: unverified` (kb/Work PB7144).

`cobol_source.py` now models the places an alphabet fixes (`_Places`, `alphabet_places`). The literals take ascending
places (GR4d.2), the characters of an ALSO phrase share one (GR4d.6), and every unlisted character sits above every listed
one (GR4d.3). A THROUGH phrase puts its two bounds in order, but the contiguous characters between them are the native
set's (GR4d.5), so the phrase's end and every character listed after it keep no order against an unlisted character. A
character the clause lists twice has no place the standard gives. A clause is read up to its first element the reading
does not follow (a numeric literal, a figurative constant other than SPACE, a multi-character THROUGH or ALSO literal);
characters after it count as unlisted.

The value an operand can hold comes from `_literal_values`: a literal, or an unqualified elementary alphanumeric item
whose VALUE clause and every MOVE of a literal into it are the only writes the program text allows. The item is declared
once in its unit, in WORKING-STORAGE with a VALUE clause or as the one record of a sort file, with no EXTERNAL, GLOBAL,
REDEFINES, OCCURS or RENAMES clause on it or a group above it, and named by no FILE STATUS or RELATIVE KEY clause.
Every mention of it, of its condition-names or of a group above it in the procedure division is a read (DISPLAY, IF,
EVALUATE, SORT, PERFORM without VARYING, the sender of a MOVE, a RELEASE without FROM) or a MOVE of such a literal by its
own name. ACCEPT, CALL USING, STRING, READ INTO, SET, a MOVE from an item and the rest end the tracking. A sort file's key
also needs every SORT of the file to have no USING, and no MERGE of it. The refactor that shares `_aliased_names` with
`_constant_values` changes nothing there.

With those, three rules replace the old refusals:

- A relation passes when every pair of values its operands can hold has a definite order (`_Places.compare_values`: the
  shorter operand extended with spaces, the first unequal pair deciding, §1985:VI.6.3.1.1.2 GR1, GR2). Two listed
  characters, a listed and an unlisted one, and the two characters of an ALSO phrase pass. Two different unlisted ones are
  still refused.
- A condition-name or EVALUATE THRU range passes when every value of its subject is definitely in or out of it
  (§1985:VI.6.3.1.3 p2, §1985:VI.6.13.4 GR1g): out when below the lower bound or above the upper, in when neither. An
  unlisted upper bound against a listed value is settled; against an unlisted value it is not. An EVALUATE with several
  subjects, or a subject that is not one tracked item, is refused.
- A SORT key passes when every two values it can hold have a definite order and, with no DUPLICATES phrase, no two
  different values stand at one place, since the order of equal keys is undefined (§1985:XI.4.4.4 GR4). That is the
  listed characters plus at most one distinct unlisted value.

Item 5 of the note, the agreement count, is not taught. `w85_pb7024_native_default_agreement` does not use the pattern
the note describes (its second line compares a relation with the first key a SORT returns, which reads a native place), and
row 1985-GR-VI.4.4.4-6 is witnessed by `w85_pb7024_native_sequence_figuratives` and `g85_bf07_01`. The test is deleted, with
its GnuCOBOL measurement and points record.

`w85_pb7024_collating_relations_sort` clears. Two edits make its program text settle every order it reads: its T1 and T2
sorts, whose keys B and D need no other unlisted key, move to a second sort file (`TFILE`, input and output procedures
of their own), and `WS-L` and `WS-M` start at `"Z"` and `"B"` instead of SPACE, because a space against the unlisted upper
bound `"C"` has no fixed order. Its output is unchanged; WiseOwl's run of the edited program matches `.out` and GnuCOBOL's
verdict is the one already recorded (FAIL at line 21, the contained program not inheriting the sequence, §1985:VI.4.4.4
GR2).

Checks: the cobol_source self-test gains `case_literal_alphabet_fixes_the_orderings_its_places_decide`, 25 expectations,
each pass beside its refusal (unlisted against unlisted, a range whose membership varies, a sort with two unlisted keys, a
USING sort, a MERGE, a tied key, an item a MOVE from an item or an ACCEPT or a CALL may write, a name declared twice, an item
in a redefined group, a duplicated alphabet character, an EVALUATE with ALSO). Run over all 11894 case programs, the new
lint drops 85 refusals in 51 programs (12 of them in the cleared test) and adds none. Of the other 50, 49 are
`portable: unverified` and one is in `_unassigned`; they stay as they are here, and are candidates to clear.

The records the cleared test needs are recorded: `status-reads/85`, the coverage points, and the GnuCOBOL baseline. At
edition 85 `obligations.py` goes from 7 rows lacking a cleared test (accepted-uncleared 2, no-test 5) to 5 (accepted-uncleared
0, no-test 5): rows 1985-GR-VI.4.4.4-7 and -8 gain a cleared witness. `suite_status.py --edition 85` goes from rows 7, NIST 219
to rows 5, NIST 203; points 294, awaiting 1 and second compiler 4 do not move.

Review round 1 found that the item's values ignored a JUSTIFIED receiver: a MOVE of 'A1' to `PIC X JUSTIFIED RIGHT` was
modelled as 'A', though the item holds '1' (§1985:VI.5.6.4 GR1), so a relation the native order decides passed. `_fill` now
right-aligns a MOVE'd literal into a JUSTIFIED item and truncates on the left; a VALUE clause and a figurative constant are
unaffected (§1985:VI.5.15.4 GR1c, §1985:IV.4.2.2.2.3 GRL2.1). Two docstring citations were corrected (SR4b, GRL2.1).


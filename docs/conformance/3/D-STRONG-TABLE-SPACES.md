- **D-STRONG-TABLE-SPACES — two strongly-typed groups of one type whose OCCURS DYNAMIC tables differ in capacity (§2023:8.8.4.2.12,
  §2014:8.8.4.1.1.9).** The rule for strongly-typed groups compares corresponding elementary items and says nothing of an element that
  only one operand has. Two groups of one type are also compatible groups (§2023:8.5.1.12.1, §2014:8.5.1.9), and the rule for two
  tables "subordinate to the comparison of two compatible groups" states the case: "If the two tables do not have the same current
  capacity, comparison continues by comparing each successive remaining element of the larger table with spaces" (§2023:14.6.9.3,
  §2014:8.5.1.6.3.5.2). **Wise Owl COBOL applies it**: the elements both tables have are compared first, then each elementary item of each
  remaining element, in order, with spaces, then the items after the table. The capacities themselves are not compared, so remaining
  elements that hold only spaces leave the groups equal. An item whose comparison with the figurative constant SPACE the standard
  defines is compared by that rule: class alphabetic, alphanumeric or national (§2023:8.8.4.2.7, §2023:8.8.4.2.9), and an integer of usage
  display or national by its digits (§2023:8.8.4.2.5). **The standard defines no comparison with spaces for the others**, and Wise Owl COBOL takes
  them as unequal to spaces whatever they hold: a boolean, pointer, object reference or message tag makes the groups unequal
  (no order is asked of them, §2023:8.8.4.2.3 SR4, §2014:8.8.4.1.1.2 SR4), and a numeric item that is not an integer, or is not of usage
  display or national, or an index data item, is greater than spaces. Every value of these kinds is a value and none is spaces, and digits follow the space in the native
  collating sequence, so a numeric item is ordered as the integer of usage display is. <!-- maintainers: Witnesses:
  `conformance:cases/8.8.4.2-Simple-relation-conditions/pb7914_strong_group_dynamic_table`, `pb7914_strong_group_table_positions`,
  `conformance:wiseowl/cases/8.8.4.2-Simple-relation-conditions/pb7914_strong_group_remaining_elements`. -->

- **D-ODO-RECEIVING — an occurs-depending group that holds its own DEPENDING ON item is tested when it receives** (rows `GR-13.18.38.4-7`,
  `2014-GR-13.18.38.3-7`, `2002-GR-13.16.36.3-7`). §2023:13.18.38.4 GR7 (§2014:13.18.38.3 GR7, §2002:13.16.36.3 GR7) asks that data-name-1 "shall fall within the
  bounds from integer-1 through integer-2" when "any data item subordinate or superordinate to the subject of entry is referenced", and sets
  EC-BOUND-ODO when it does not. GR8 b) uses "the maximum length of the group" when the group is a receiving operand. **WiseOwl COBOL's reading:** a receiving
  reference is a reference, and GR8 b) chooses the length of the operation without lifting GR7. So with checking for EC-BOUND-ODO on, MOVE, INITIALIZE,
  STRING, UNSTRING, ACCEPT, READ INTO and RETURN INTO, and the BY REFERENCE and RETURNING operands of CALL and INVOKE, set the condition when the count is out
  of bounds before the statement stores, whether data-name-1 lies inside the group or outside it. The first MOVE or READ INTO into a record whose
  count has had no valid value sets it too; a program that turns the checking on gives the count a value first. With checking off (the default) the
  statement stores the maximum length and the count becomes what is stored. **Rejected reading:** no test when data-name-1 is inside, because the
  store does not read the count; no rule says so, and the condition would then depend on where data-name-1 is described. `SET … TO ADDRESS OF` the group
  references its address and not its content, and is not tested. Witness:
  `conformance:cases/13.18.38-OCCURS/pb9173_receiving_group_count_out_of_bounds`.

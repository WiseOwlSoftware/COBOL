## Entry 4816 — 2026-12-16 00:52 PST — PB6894 landed: GR9's variable-length group MOVE and the occurs-depending group receiver are emit-tree nodes

A MOVE between groups one or both of which is variable-length (§2023:14.9.25.4 GR9) now builds as a Move node: the receiver's `FromVarImage` of the
sender's carrier, reshaped when the two shapes differ, with a fixed-length group on either side and an OCCURS DEPENDING count passed where data-name-1
lies outside the group. A group image stored into an occurs-depending group is a node too (§2023:13.18.38.4 GR8a and GR8b), which also converts SET of
its condition-name. Every probe printed the same output and IL before and after. The note's other lines are handed to the notes and families that own
them: storage cells and views to PB6878, computed senders to the arithmetic families, the activation-boundary record to CALL and INVOKE.

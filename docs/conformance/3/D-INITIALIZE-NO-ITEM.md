- **D-INITIALIZE-NO-ITEM — INITIALIZE identifies identifier-1 also when its phrases select no item.** The VALUE and REPLACING phrases can leave
  nothing to store: `INITIALIZE T (K) ALL TO VALUE` where no item of `T` has a VALUE clause, `INITIALIZE T (K) REPLACING NUMERIC DATA BY 1`
  where none is numeric (§2023:14.9.20.4 GR5). GR4 describes the effect as a series of implicit MOVE or SET statements, which is then empty, and does not say
  what becomes of identifier-1. The compiler reads the general rule: identification is done "as the first operation of the execution of
  that statement" (§2023:14.6.4), and identifier-1 "is the receiving operand" (§2023:14.9.20.3 SR7) whichever of its items are stored. So its
  subscripts and its reference modifier are evaluated, and the conditions of a reference are set where checking is on: EC-BOUND-SUBSCRIPT,
  EC-BOUND-REF-MOD, EC-BOUND-ODO for the DEPENDING ON item of a group, and EC-DATA-PTR-NULL for a based item with no address. An element past the current capacity of
  a dynamic-capacity table is created, as for every receiving operand (§2023:8.5.1.9.3, D-DYNREF). No item is stored. The same holds where only occurrences of
  a table could be stored and there are none.
  <!-- maintainers: Code: `InitializeEmitter.Identify`, asked where `BoundInitialize.StoresUnconditionally` is false. Witnesses:
  `conformance:cases/14.9.20-INITIALIZE/initialize_subscript_when_no_item_is_selected`,
  `conformance:cases/8.5.1.9.3-Dynamic-capacity-tables/initialize_creates_an_element_it_stores_nothing_in` and
  `conformance:wiseowl/cases/14.9.20-INITIALIZE/initialize_identified_when_no_item_is_selected`. -->

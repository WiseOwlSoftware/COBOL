- **D-DYNREF — which references create an element of a dynamic-capacity table: the receiving ones, and an operand that is also
  sending is read first.** §2023:8.5.1.9.3 (§2014:8.5.1.6.3.2) creates the element when "a reference is made to a
  dynamic-capacity table as a receiving operand with a subscript that exceeds the current capacity", and §2023:8.5.1.9.2
  (§2014:8.5.1.6.3.1) makes a sending reference behave as one to a fixed table of the current capacity, so the same
  subscript is EC-BOUND-SUBSCRIPT there. An identifier passed BY REFERENCE and a RETURNING identifier of CALL and INVOKE are
  receiving operands by their own rules (§2023:14.9.4.3 SR5, SR9; §2023:14.9.23.3 SR20, SR22): the element is created when the
  statement identifies it, under the checking in effect for the statement, whether or not the activated element stores into
  it. The text leaves three cases open. **A function's argument** is passed by reference and no rule calls it a receiving
  operand; §2023:13.7.3 SR5 (§2002:13.6.2 SR5) says a function's formal parameter "shall not be specified as a receiving
  operand", so the argument is a **sending** operand and an element past the capacity is EC-BOUND-SUBSCRIPT before the
  function is activated. **An operand that is both** (the TO operand of ADD, a STRING POINTER, a TALLYING or REPLACING item, the
  data-pointer of SET UP BY and FREE) is read before it is stored into, so the **sending** rule applies first:
  EC-BOUND-SUBSCRIPT, and no element. With checking off the statement reads the value a new occurrence starts with and the
  element is created by the store. In every statement the value is taken before the receiving element is created, so
  `MOVE E (3) TO E (3)` past the capacity creates nothing. **A resultant that takes no value** because of the size error
  condition keeps "the content that existed at the start of the execution of the arithmetic statement" (§2023:14.7.5); there
  was no element then, and none is created. Reference modification does not change the role: a receiving `E (3) (2:1)` creates the element, whose other
  positions hold what a new occurrence starts with. <!-- maintainers: Code: `PlaceTree.ReferenceElements` (activations and STRING INTO) and
  `PlaceTree.AfterValue` (every store). Witnesses: `conformance:cases/8.5.1.9.3-Dynamic-capacity-tables/pb8040_call_creates_element`,
  `conformance:cases/8.5.1.9.3-Dynamic-capacity-tables/pb8041_receiving_slice_and_group`,
  `conformance:wiseowl/cases/8.5.1.9-Dynamic-capacity-tables/pb8041_function_argument_is_sending`,
  `conformance:wiseowl/cases/8.5.1.9-Dynamic-capacity-tables/pb8041_sending_and_receiving_operand`,
  `conformance:wiseowl/cases/8.5.1.9-Dynamic-capacity-tables/pb8041_size_error_creates_nothing`. -->

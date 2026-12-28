- **D-OMITTED-ADDRESS — ADDRESS OF an omitted parameter, written as an argument, raises the omitted-argument condition of its
  element (§2023:14.9.4.4 GR12; §2023:8.4.3.2.4 GR8; §2023:14.9.23.4 GR10)**: a reference to a parameter whose omitted-argument
  condition is true sets EC-PROGRAM-ARG-OMITTED, EC-FUNCTION-ARG-OMITTED or EC-OO-ARG-OMITTED "except as an argument or in the
  omitted-argument condition". `ADDRESS OF G` in a SET statement or a relation is such a reference. In `CALL P USING ADDRESS OF G` the
  argument is the data-address-identifier, which "creates a unique data item of class pointer and category data-pointer that contains
  the address of identifier-1" (§2023:8.4.3.11.4 GR1); G is identifier-1 of it and is not itself the argument. The exception has a
  meaning only for the parameter written as the argument, whose corresponding parameter is then omitted in its turn (§2023:8.8.4.8.4
  GR1c); a pointer is supplied, so nothing is omitted in the activated element. **Wise Owl COBOL raises the condition there too when its
  checking is enabled**; with checking off the address of an omitted parameter is NULL. The texts of COBOL-2002 (§2002:14.8.4.3 GR12,
  §2002:8.4.2.2.3 GR7, §2002:14.8.22.3 GR10, all three with EC-PROGRAM-ARG-OMITTED; §2002:8.4.2.11.3 GR1) and COBOL-2014
  (§2014:14.9.4.3 GR12, §2014:8.4.2.2.3 GR8, §2014:14.9.22.3 GR10; §2014:8.4.2.11.3 GR1) have the same words, and the determination is
  the same. Rejected: to pass NULL without a raise, which hides in the activated element that no address was available.
  <!-- maintainers: Code site: `PtrEmitter.AddressOf` through `PlaceTree.OmittedChecked`; pinned by
  `conformance:wiseowl/cases/14.9.4-CALL/pb8182_address_of_omitted_as_argument`, beside
  `conformance:cases/14.9.4-CALL/pb8182_address_of_omitted_parameter` for the statements the text decides. --> D-OMITTED-INTRINSIC decides the
  neighboring case, an omitted parameter given to an intrinsic function.

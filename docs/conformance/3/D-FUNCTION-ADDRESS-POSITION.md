- **D-FUNCTION-ADDRESS-POSITION — `ADDRESS OF FUNCTION` is an identifier, written wherever an operand of class pointer is** (the ISO text's reading, no
  latitude). The figure of §2023:8.4.3.1.2 Format 9 prints the data-address-identifier and the program-address-identifier, and §2023:8.4.3.1.3 SR10 names the same two
  (§2014:8.4.2.1.1 Format 9 and §2014:8.4.2.1.2 SR10 alike); the function-address-identifier (§2023:8.4.3.12, §2014:8.4.2.12) is in neither. Its own clause makes it an
  identifier: "This identifier format shall not be specified as a receiving operand" (§2023:8.4.3.12.3 SR3, §2014:8.4.2.12.2 SR3), "creates a unique data item of class
  pointer and category function-pointer" (§2023:8.4.3.12.4 GR1, §2014:8.4.2.12.3 GR1), and "the value of the address-identifier" (GR4). No general format names it either:
  Format 8 of SET writes `TO identifier-13` (§2023:14.9.39.2), so read as no identifier it could be written nowhere, SET included. §2023:D.9.3.1 says that
  function-addresses "can be passed to other source elements". It is therefore a sending operand of SET, a relation condition, EVALUATE, INITIALIZE REPLACING, and
  an argument, also BY REFERENCE (§2023:14.9.4.3 SR4: an address-identifier "is a sending operand"); as a receiving operand it is refused. COBOL 2002 has no such format, and it is
  refused there as an element of COBOL 2014. <!-- maintainers: Decided with kb/Work PB9452. --> <!-- maintainers: Code site: the grammar's `addressIdentifier`, `AddressIdentifierBinder.BindFunctionAddress`. -->

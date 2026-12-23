- **D-FUNCTION-ADDRESS-POSITION — `ADDRESS OF FUNCTION` is written in a SET statement alone** (the ISO text's reading, no latitude). §2023:8.4.3.1.2 lists
  the formats of an identifier, and its Format 9, the address-identifier, is the data-address-identifier or the program-address-identifier;
  §2023:8.4.3.1.3 SR10 names the same two (§2014:8.4.2.1.1 Format 9 and §2014:8.4.2.1.2 SR10 alike). A function-address-identifier
  (§2023:8.4.3.12, §2014:8.4.2.12) is therefore no identifier, and the positions that take "identifier" do not take it: a relation condition
  (`IF FP = ADDRESS OF FUNCTION FA`), an EVALUATE operand, an argument, INITIALIZE REPLACING. The SET statement prints it by name in the format that sets a
  function-pointer, and there it is accepted. A program tests a function-pointer against a function's address through a second function-pointer:
  `SET FQ TO ADDRESS OF FUNCTION FA`, then `IF FP = FQ`. `ADDRESS OF PROGRAM` and `ADDRESS OF` a data item are identifiers and are accepted in all of these
  positions. Decided with kb/Work PB8104. Code site: the grammar's `sendingIdentifier` and `functionAddressIdentifier`.

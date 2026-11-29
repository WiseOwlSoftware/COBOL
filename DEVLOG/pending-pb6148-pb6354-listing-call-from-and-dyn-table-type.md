## The CALL graph names a method as its source unit; the data map's dynamic table is no runtime class

PB6148: `CrossReferenceBuilder.Calls` mapped only Program symbols to a FROM, so a CALL or CANCEL inside a method (or function) printed `-`.
A method is no cross-reference symbol, so `ListingEdge` gained `FromUnit` (the unit's `ListingProgram.Name`) used when no program
symbol stands for the line's unit; text and HTML print it. Re-probe (oocall.cob, --std 2023 xref): before `-  26  CALL  MAINQ`, after `M1  26  CALL  MAINQ`.

PB6354: the data map printed `.NET T1 : CobolDynTable<string>`. `DataItem.ListedFieldType` spells a dynamic table as `dynamic table of <element>`;
`FieldType` stays the emitters'. The PB6226 review lead R1-1 is folded in: `ListingDynamicCapacity.CapacityRegister` and
`ListingDataItem.CapacityOf` link the table and its CAPACITY IN register by entry id (rows print `CAPACITY IN #n` and `CAPACITY OF #n`).
JSON schema regenerated (new `fromUnit`, `capacityRegister`, `capacityOf`).

Tests: ListingCallGraphTests (method/factory-method CALL and CANCEL FROM), ListingDataMapTests (links, no runtime class name); Listing filters green
in Conformance (100), Unit (1084).

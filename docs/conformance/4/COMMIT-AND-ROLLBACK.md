---
order: 2
---
2. **Commit and rollback** (E.3.2 item 2 / A.3 items 6 and 7 / **Annex A.4.3**, Claimed) — provided for every file
   §2023:9.1.18.2 admits, complete for the sequential and the keyed organizations (§5, A.4.3). <!-- maintainers: The slot keeps its number because the facility's documentation is cited as "§4 item 2" throughout. --> The I-O-CONTROL `APPLY COMMIT` clause (§2023:12.4.6.3), the `COMMIT` and `ROLLBACK` statements (§2023:14.9.7,
   §2023:14.9.36) and the EC-FLOW-APPLY-COMMIT / EC-FLOW-COMMIT / EC-FLOW-ROLLBACK conditions are provided for every file
   §2023:9.1.18.2 admits (*"Apart from sort-merge files and report writer files, any type of file on a mass storage device
   may be specified."*): RELATIVE and INDEXED files and SEQUENTIAL and
   LINE SEQUENTIAL files and the print stream (the
   determinations are §5's A.4.3 row). The whole facility is a COBOL-2023 addition (E.3.2 item 2), so below
   `--std 2023` `APPLY` and `COMMIT` are user-defined words and the clause and the statements draw the ordinary diagnostic for an element of a later edition instead (COBOL0900). A program of those editions may use the words as its own names: `COMMIT.` alone on a line is the header of a paragraph.

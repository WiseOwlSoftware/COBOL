*>--- conformance-case
*> id: one-external-name-for-a-program-and-an-item
*> rules: [GR-8.3.2.2-p10, 2014-GR-8.3.1.1.1-p10, 2002-GR-8.3.1.1.1-p10]
*> flag: {kind: syntax, at: {from: 2002},
*>    conflict: "the program and the item have one externalized name; the rule does not say which of the two is wrong",
*>    why: "both names are literals of one source unit, and the text says that they shall not name two kinds of entity"}
*> control: two_external_names_for_a_program_and_an_item
*> source-format: free
*>---
*> §2023:8.3.2.2, §2014:8.3.1.1.1 and §2002:8.3.1.1.1: "Within a run unit, all instances of a given name that is externalized to the
*> operating environment shall identify the same kind of entity or item."
*> The outermost program and an item described with the EXTERNAL clause are externalized as SHAREDNAME: a program and a data item. One
*> source unit has both, so every run unit it is in has both.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24KIND AS "SHAREDNAME".  *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN-ITEM PIC X(4) EXTERNAL AS "SHAREDNAME".  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.

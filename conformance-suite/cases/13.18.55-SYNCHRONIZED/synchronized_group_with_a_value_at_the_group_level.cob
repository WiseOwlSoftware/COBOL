*>--- conformance-case
*> id: synchronized_group_with_a_value_at_the_group_level
*> rules: [GR-13.18.55.4-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.55.4 GR1: "When this clause is specified for a group item, it is treated as though it had instead been
*> separately specified for each of the subordinate elementary items for which this clause is permitted."
*> "If a VALUE clause is specified at the group level, subordinate items within that group shall not be described with a
*> JUSTIFIED or SYNCHRONIZED clause" (§2023:13.18.63.3 SR14), so the clause is permitted for neither GA nor GB, and the
*> SYNCHRONIZED clause of G is as if specified for neither of them. The entry breaks no rule, and the value AB is the A of GA
*> and the B of GB.
*> A compiler that gives the clause to every subordinate item refuses the group by SR14.
IDENTIFICATION DIVISION.
PROGRAM-ID. SYNGVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G SYNCHRONIZED VALUE "AB".
    05 GA PIC X.
    05 GB PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY GA "/" GB
    STOP RUN.
